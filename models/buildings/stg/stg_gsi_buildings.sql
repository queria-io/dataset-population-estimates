{# 国土地理院最適化ベクトルタイルの建物のうち、PLATEAU に無い建物。PLATEAU の建物がある市区町村だけ。
   PLATEAU が市区町村の一部しか覆っていない所や、調査の後に建った建物を補う。

   建物の代表点 (外形の重心) が町丁・字等の境界の中にあり、PLATEAU の建物の外形と重ならないものを使う。
   用途は分からないので building_class は unknown。地上階数は種別から当てる
   (普通建物 2 階、堅ろう建物 4 階、高層建物 12 階)。無壁舎と 20 m² 未満の建物は除く。
   タイルの境をまたぐ建物はタイルごとに別の行になる。 #}
{% set city_codes = var('buildings_city_codes', []) %}

WITH plateau AS (
    SELECT geometry
    FROM plateau.buildings.buildings
{% if city_codes | length > 0 %}
    WHERE city_code IN ({% for c in city_codes %}'{{ c }}'{% if not loop.last %}, {% endif %}{% endfor %})
{% endif %}
),

small_area AS (
    SELECT key_code, prefecture_code || city_code AS city_code, geometry
    FROM e_stat.boundary.small_area_boundaries
    WHERE LENGTH(key_code) IN (9, 11)
      AND prefecture_code || city_code IN (SELECT DISTINCT city_code FROM plateau.buildings.buildings)
{% if city_codes | length > 0 %}
      AND prefecture_code || city_code IN ({% for c in city_codes %}'{{ c }}'{% if not loop.last %}, {% endif %}{% endfor %})
{% endif %}
),

gsi AS (
    SELECT
        tile_x,
        tile_y,
        feature_index,
        type,
        ST_Centroid(geometry) AS point,
        -- 経緯度の面積を m² に直す (建物の大きさなら球面の近似で足りる)
        ST_Area(geometry) * 111320 * 110574 * COS(RADIANS(ST_Y(ST_Centroid(geometry)))) AS footprint_m2,
        CASE type WHEN '普通建物' THEN 2 WHEN '堅ろう建物' THEN 4 ELSE 12 END AS storeys
    FROM gsi.base_map.building
    WHERE type IN ('普通建物', '堅ろう建物', '高層建物')
),

located AS (
    SELECT g.*, s.key_code, s.city_code
    FROM gsi AS g
    INNER JOIN small_area AS s ON ST_Contains(s.geometry, g.point)
    WHERE g.footprint_m2 >= 20
    -- 境界データの重なりで 2 つの町丁・字等に入るときは片方にする
    QUALIFY ROW_NUMBER() OVER (PARTITION BY g.tile_x, g.tile_y, g.feature_index ORDER BY s.key_code) = 1
)

SELECT
    'gsi:' || tile_x || '/' || tile_y || '/' || feature_index AS gml_id,
    CAST(NULL AS VARCHAR) AS building_id,
    city_code,
    key_code,
    CAST(NULL AS VARCHAR) AS usage,
    CAST(NULL AS INTEGER) AS storeys_above_ground,
    ST_Y(point) AS latitude,
    ST_X(point) AS longitude,
    'unknown' AS building_class,
    CASE
        WHEN storeys <= 2 THEN 'apartment_1_2'
        WHEN storeys <= 5 THEN 'apartment_3_5'
        ELSE 'apartment_11_over'
    END AS storey_class,
    footprint_m2 * storeys AS floor_area_m2,
    CAST(NULL AS INTEGER) AS year_of_construction,
    'gsi' AS source
FROM located AS l
WHERE NOT EXISTS (SELECT 1 FROM plateau AS p WHERE ST_Intersects(p.geometry, l.point))
