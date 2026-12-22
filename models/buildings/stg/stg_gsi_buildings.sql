{# 国土地理院最適化ベクトルタイルの建物のうち、PLATEAU に無い建物。全国の町丁・字等。
   PLATEAU の無い市区町村はこの建物だけで推計する。PLATEAU のある市区町村では、PLATEAU が市区町村の
   一部しか覆っていない所や、調査の後に建った建物を補う。

   町丁・字等に置いた建物 (stg_gsi_located) のうち、代表点が PLATEAU の建物の外形と重ならないものを使う。
   用途は分からないので building_class は unknown。地上階数は種別から当てる
   (普通建物 2 階、堅ろう建物 4 階、高層建物 12 階)。
   タイルの境をまたぐ建物はタイルごとに別の行になる。 #}
{% set city_codes = var('buildings_city_codes', []) %}

WITH located AS (
    SELECT
        tile_x,
        tile_y,
        feature_index,
        point,
        footprint_m2,
        key_code,
        LEFT(key_code, 5) AS city_code,
        CASE type WHEN '普通建物' THEN 2 WHEN '堅ろう建物' THEN 4 ELSE 12 END AS storeys
    FROM {{ ref('stg_gsi_located') }}
),

plateau AS (
    SELECT city_code, geometry
    FROM plateau.buildings.buildings
{% if city_codes | length > 0 %}
    WHERE city_code IN ({% for c in city_codes %}'{{ c }}'{% if not loop.last %}, {% endif %}{% endfor %})
{% endif %}
),

-- PLATEAU の建物と重なる地理院の建物。PLATEAU のある市区町村の建物だけを調べる
overlapping AS (
    SELECT DISTINCT l.tile_x, l.tile_y, l.feature_index
    FROM located AS l
    INNER JOIN plateau AS p ON ST_Intersects(p.geometry, l.point)
    WHERE l.city_code IN (SELECT DISTINCT city_code FROM plateau)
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
FROM located
ANTI JOIN overlapping USING (tile_x, tile_y, feature_index)
