"""地点から最寄りの施設までの道路距離を測る。

道路の線を STEP メートル以下に刻んで網にし、地点と施設を最寄りの刻みの点につなぐ。
施設の全部を出発点にした最短経路を 1 回計算し、各地点までの距離を返す。
"""

import numpy as np
import shapely
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra
from scipy.spatial import cKDTree

STEP = 20


def to_meters(latitude, longitude, base_latitude):
    """緯度経度を、基準の緯度のまわりのメートル座標にする。"""
    return np.c_[
        np.asarray(longitude, dtype=float) * 111320 * np.cos(np.radians(base_latitude)),
        np.asarray(latitude, dtype=float) * 110574,
    ]


class Roads:
    """道路の線 (WKB の LINESTRING) から作る網。同じ座標の頂点を 1 つの点として線をつなぐ。"""

    def __init__(self, wkb, base_latitude):
        self.base_latitude = base_latitude
        coordinates, line = shapely.get_coordinates(shapely.from_wkb(wkb), return_index=True)
        meters = to_meters(coordinates[:, 1], coordinates[:, 0], base_latitude)
        same_line = line[1:] == line[:-1]
        # 頂点の間を STEP 以下に刻む。各頂点の後ろに、次の頂点までの刻みの点を足す
        pieces = np.ones(len(coordinates), dtype=np.int64)
        pieces[:-1][same_line] = np.maximum(np.ceil(np.hypot(*(meters[1:] - meters[:-1]).T)[same_line] / STEP), 1)
        start = np.repeat(np.arange(len(coordinates)), pieces)
        ratio = (np.arange(len(start)) - np.repeat(np.cumsum(pieces) - pieces, pieces)) / np.repeat(pieces, pieces)
        end = np.minimum(start + 1, len(coordinates) - 1)
        coordinates = coordinates[start] + (coordinates[end] - coordinates[start]) * ratio[:, None]
        line = line[start]
        key = np.round(coordinates * 1e7).astype(np.int64)
        _, first, node = np.unique(key[:, 0] * 4_000_000_000 + key[:, 1], return_index=True, return_inverse=True)
        self.points = to_meters(coordinates[first, 1], coordinates[first, 0], base_latitude)
        same_line = line[1:] == line[:-1]
        a, b = node[:-1][same_line], node[1:][same_line]
        self.a, self.b = np.unique(np.c_[np.minimum(a, b), np.maximum(a, b)], axis=0).T
        self.length = np.maximum(np.hypot(*(self.points[self.a] - self.points[self.b]).T), 0.01)
        self.tree = cKDTree(self.points)

    def nearest(self, facilities, points):
        """各地点から最寄りの施設までの道路距離 (m)。道路でつながらない地点は inf。

        facilities と points は (緯度, 経度) の配列。道路までの直線距離を両端に足す。
        """
        count = len(self.points)
        if len(facilities) == 0:
            return np.full(len(points), np.inf)
        gap, node = self.tree.query(to_meters(facilities[:, 0], facilities[:, 1], self.base_latitude))
        first = np.full(count, np.inf)
        np.minimum.at(first, node, np.maximum(gap, 0.01))
        node = np.flatnonzero(np.isfinite(first))
        graph = coo_matrix(
            (np.r_[self.length, first[node]], (np.r_[self.a, np.full(len(node), count)], np.r_[self.b, node])),
            shape=(count + 1, count + 1),
        ).tocsr()
        distance = dijkstra(graph, directed=False, indices=count)
        gap, node = self.tree.query(to_meters(points[:, 0], points[:, 1], self.base_latitude))
        return distance[node] + gap
