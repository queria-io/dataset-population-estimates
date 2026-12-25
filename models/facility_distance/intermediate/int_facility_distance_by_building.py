"""建物ごとの、最寄りの食料品店と医療機関までの道路距離 (m)。1 行が 1 棟。

道路は国土地理院最適化ベクトルタイルの道路中心線・徒歩道・石段 (gsi.base_map.road) で、高速道路を除く。
都道府県ごとに、建物のあるズーム 12 のタイル (約 10km) とその隣のタイルの道路で網を作る。
道路で施設につながらない建物 (道路の無い離島など) の距離は NULL。

<種類>_is_approximate は、最寄りの施設の位置が町・大字・丁目までしか決まっていない建物。位置が番地・街区まで
決まった施設だけで測った距離のほうが長い建物を true にする。
"""

import numpy as np
import pyarrow as pa

import road_distance

KINDS = ["food_store", "medical_institution"]
# 施設を探す範囲を、県の建物の外接矩形からこの度数だけ広げる
MARGIN = 0.3


def tile(latitude, longitude):
    """ズーム 16 のタイルの番号。"""
    x = np.floor((longitude + 180) / 360 * 65536).astype(np.int64)
    y = np.floor((1 - np.arcsinh(np.tan(np.radians(latitude))) / np.pi) / 2 * 65536).astype(np.int64)
    return x, y


def roads(session, latitude, longitude):
    x, y = tile(latitude, longitude)
    cells = np.unique(np.c_[x // 16, y // 16], axis=0)
    near = np.unique((cells[:, None, :] + np.array([[i, j] for i in (-1, 0, 1) for j in (-1, 0, 1)])[None]).reshape(-1, 2), axis=0)
    session.register("facility_distance_cells", pa.table({"cell_x": near[:, 0], "cell_y": near[:, 1]}))
    wkb = session.sql(f"""
        SELECT ST_AsWKB(r.geometry) AS wkb
        FROM gsi.base_map.road AS r
        WHERE r.motorway <> 1
          AND r.tile_x BETWEEN {near[:, 0].min() * 16} AND {near[:, 0].max() * 16 + 15}
          AND r.tile_y BETWEEN {near[:, 1].min() * 16} AND {near[:, 1].max() * 16 + 15}
          AND (r.tile_x // 16, r.tile_y // 16) IN (SELECT (cell_x, cell_y) FROM facility_distance_cells)
    """).fetchnumpy()["wkb"]
    session.unregister("facility_distance_cells")
    return road_distance.Roads([bytes(w) for w in wkb], float(latitude.mean()))


def model(dbt, session):
    dbt.config(materialized="table")
    points = dbt.ref("int_facility_distance_points")
    facilities = dbt.ref("stg_facility_distance_facilities")
    tables = []
    for (code,) in points.project("prefecture_code").distinct().order("prefecture_code").fetchall():
        p = points.filter(f"prefecture_code = '{code}'").project("gml_id, key_code, latitude, longitude").fetchnumpy()
        latitude, longitude = p["latitude"], p["longitude"]
        network = roads(session, latitude, longitude)
        where = (
            f"latitude BETWEEN {latitude.min() - MARGIN} AND {latitude.max() + MARGIN} "
            f"AND longitude BETWEEN {longitude.min() - MARGIN} AND {longitude.max() + MARGIN}"
        )
        columns = {"gml_id": p["gml_id"], "key_code": p["key_code"]}
        for kind in KINDS:
            f = facilities.filter(f"facility_type = '{kind}' AND {where}").project("latitude, longitude, is_approximate_location").fetchnumpy()
            located = np.c_[f["latitude"], f["longitude"]]
            approximate = np.asarray(f["is_approximate_location"], dtype=bool)
            distance = network.nearest(located, np.c_[latitude, longitude])
            columns[f"{kind}_distance_m"] = pa.array(distance, mask=~np.isfinite(distance))
            exact = network.nearest(located[~approximate], np.c_[latitude, longitude]) if approximate.any() else distance
            columns[f"{kind}_is_approximate"] = pa.array(distance < exact)
        tables.append(pa.table(columns))
    return pa.concat_tables(tables)
