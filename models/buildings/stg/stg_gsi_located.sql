{# 国土地理院最適化ベクトルタイルの建物を、代表点 (外形の重心) が入る町丁・字等に置く。全国。
   無壁舎と 20 m² 未満の建物は除く。境界データの重なりで 2 つの町丁・字等に入るときは、コードの小さいほうにする。
   PLATEAU との重なりは int_gsi_buildings で除く。重い空間結合を段に分けるため、hidden のテーブルにする。

   建物の ID (gsi_id) は代表点の経緯度を小数第 6 位 (約 10cm) で書いたもの。タイルの番号とタイル内の順番は
   地理院の更新で変わるが、代表点は建物の形が変わらない限り変わらない。同じタイルに同じ形の建物が
   重ねて入っていることがあり、代表点が同じ建物は 1 つにする。 #}
{% set city_codes = var('buildings_city_codes', []) %}

WITH small_area AS (
    SELECT key_code, prefecture_code || city_code AS city_code, geometry
    FROM e_stat.boundary.small_area_boundaries
    WHERE LENGTH(key_code) IN (9, 11)
{% if city_codes | length > 0 %}
      AND prefecture_code || city_code IN ({% for c in city_codes %}'{{ c }}'{% if not loop.last %}, {% endif %}{% endfor %})
{% endif %}
),

gsi AS (
    SELECT *
    FROM (
        SELECT
            tile_x,
            tile_y,
            feature_index,
            type,
            ST_Centroid(geometry) AS point,
            -- 経緯度の面積を m² に直す (建物の大きさなら球面の近似で足りる)
            ST_Area(geometry) * 111320 * 110574 * COS(RADIANS(ST_Y(ST_Centroid(geometry)))) AS footprint_m2
        FROM gsi.base_map.building
        WHERE type IN ('普通建物', '堅ろう建物', '高層建物')
    )
    WHERE footprint_m2 >= 20
)

SELECT *
FROM (
SELECT
    printf('%.6f,%.6f', ST_Y(ANY_VALUE(g.point)), ST_X(ANY_VALUE(g.point))) AS gsi_id,
    g.tile_x,
    g.tile_y,
    g.feature_index,
    ANY_VALUE(g.type) AS type,
    ANY_VALUE(g.point) AS point,
    ANY_VALUE(g.footprint_m2) AS footprint_m2,
    MIN(s.key_code) AS key_code
FROM gsi AS g
INNER JOIN small_area AS s ON ST_Contains(s.geometry, g.point)
GROUP BY g.tile_x, g.tile_y, g.feature_index
)
QUALIFY ROW_NUMBER() OVER (PARTITION BY gsi_id ORDER BY tile_x, tile_y, feature_index) = 1
