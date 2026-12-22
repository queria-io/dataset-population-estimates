{# 地理院の建物ごとの住宅らしさ (residential_weight)。人を配るときに延床面積に掛ける重みにする。

   地理院の建物には用途が無いので、PLATEAU の建物と重なる地理院の建物 (int_gsi_plateau_match) を手本にする。
   建物を 4 つの特徴の組で分け、組ごとに、重なる PLATEAU の建物が住宅 (一戸建・共同住宅) だった割合を求める。
   用途不明の PLATEAU の建物は数えない。
   - 種別: 普通建物・堅ろう建物・高層建物
   - 建築面積: 50・80・120・200・400・1,000 m² で 7 つに分ける
   - 周りの混み具合: 同じ 1km 区画 (3 次メッシュ) の地理院の建物の数。100・400・1,000・2,000 棟で 5 つに分ける
   - 周りとの大きさの比: 建築面積 ÷ 同じ 1km 区画の建築面積の中央値。0.7・1.5・3 倍で 4 つに分ける
   割合は、住宅の数 + 1 を建物の数 + 2 で割って求める (手本の少ない組を 1/2 に寄せる)。手本の無い組は 1/2。 #}

WITH located AS (
    SELECT
        tile_x,
        tile_y,
        feature_index,
        type,
        footprint_m2,
        FLOOR(ST_Y(point) * 120) * 10000 + FLOOR(ST_X(point) * 80) AS cell
    FROM {{ ref('stg_gsi_located') }}
),

cell_stat AS (
    SELECT cell, COUNT(*) AS buildings, MEDIAN(footprint_m2) AS median_footprint_m2
    FROM located
    GROUP BY cell
),

feature AS (
    SELECT
        l.tile_x,
        l.tile_y,
        l.feature_index,
        l.type,
        CASE
            WHEN l.footprint_m2 < 50 THEN 0 WHEN l.footprint_m2 < 80 THEN 1 WHEN l.footprint_m2 < 120 THEN 2
            WHEN l.footprint_m2 < 200 THEN 3 WHEN l.footprint_m2 < 400 THEN 4 WHEN l.footprint_m2 < 1000 THEN 5 ELSE 6
        END AS footprint_class,
        CASE
            WHEN c.buildings < 100 THEN 0 WHEN c.buildings < 400 THEN 1 WHEN c.buildings < 1000 THEN 2
            WHEN c.buildings < 2000 THEN 3 ELSE 4
        END AS density_class,
        CASE
            WHEN l.footprint_m2 / c.median_footprint_m2 < 0.7 THEN 0 WHEN l.footprint_m2 / c.median_footprint_m2 < 1.5 THEN 1
            WHEN l.footprint_m2 / c.median_footprint_m2 < 3 THEN 2 ELSE 3
        END AS relative_size_class
    FROM located AS l
    INNER JOIN cell_stat AS c USING (cell)
),

-- 手本: PLATEAU の建物と重なる地理院の建物。重なる PLATEAU の建物が複数あるときは延床面積の大きいもの
labelled AS (
    SELECT
        m.tile_x,
        m.tile_y,
        m.feature_index,
        p.building_class LIKE 'apartment%' OR p.building_class = 'detached' AS residential
    FROM {{ ref('int_gsi_plateau_match') }} AS m
    INNER JOIN {{ ref('stg_plateau_buildings') }} AS p USING (gml_id)
    WHERE p.building_class <> 'unknown'
    QUALIFY ROW_NUMBER() OVER (PARTITION BY m.tile_x, m.tile_y, m.feature_index ORDER BY p.floor_area_m2 DESC) = 1
),

rate AS (
    SELECT
        f.type,
        f.footprint_class,
        f.density_class,
        f.relative_size_class,
        (COUNT(*) FILTER (WHERE l.residential) + 1.0) / (COUNT(*) + 2.0) AS residential_weight
    FROM feature AS f
    INNER JOIN labelled AS l USING (tile_x, tile_y, feature_index)
    GROUP BY ALL
)

SELECT
    'gsi:' || f.tile_x || '/' || f.tile_y || '/' || f.feature_index AS gml_id,
    COALESCE(r.residential_weight, 0.5) AS residential_weight
FROM feature AS f
LEFT JOIN rate AS r USING (type, footprint_class, density_class, relative_size_class)
