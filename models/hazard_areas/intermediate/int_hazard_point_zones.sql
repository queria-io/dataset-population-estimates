{# 地点 × 区域の種類ごとに、地点が入る区域の最も大きい区分の順位。どの区域にも入らない地点は行が無い。

   全国の区域 (洪水だけで 2,500 万ポリゴン) と地点を直接重ねると重いので、緯度 30 秒 × 経度 45 秒 (3 次メッシュの大きさ) の
   升目の番号で先に結び、同じ升目の組だけ ST_Intersects で確かめる。区域は外接矩形が掛かるすべての升目に入れる。 #}

WITH points AS (
    SELECT
        point_id,
        longitude,
        latitude,
        FLOOR(latitude * 120)::INT AS cell_y,
        FLOOR(longitude * 80)::INT AS cell_x
    FROM {{ ref('int_hazard_points') }}
),

zone_rows AS (
    SELECT
        hazard_type,
        class_rank,
        geometry,
        xmin,
        xmax,
        UNNEST(range(FLOOR(ymin * 120)::INT, FLOOR(ymax * 120)::INT + 1)) AS cell_y
    FROM {{ ref('stg_hazard_zones') }}
),

zone_cells AS (
    SELECT
        hazard_type,
        class_rank,
        geometry,
        cell_y,
        UNNEST(range(FLOOR(xmin * 80)::INT, FLOOR(xmax * 80)::INT + 1)) AS cell_x
    FROM zone_rows
)

SELECT
    p.point_id,
    z.hazard_type,
    MAX(z.class_rank) AS class_rank
FROM points AS p
INNER JOIN zone_cells AS z USING (cell_y, cell_x)
WHERE ST_Intersects(z.geometry, ST_Point(p.longitude, p.latitude))
GROUP BY p.point_id, z.hazard_type
