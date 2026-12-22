{# 区域と突き合わせる地点。1 行が 1 地点で、その地点に住む人数を持つ。

   method = building: 建物ごとの推計 (buildings.population_by_building) の建物の代表点。
   method = mesh_250m: 建物ごとの推計が無い市区町村の分。250m メッシュを 4 × 4 の 16 区画に分け、区画の中心の点に
     メッシュの人数を等分する (町丁・字等の中に落ちた点だけで割る)。面積の割合で按分するのと同じで、
     区域の重なりを 16 点の数で測る。

   hazard_areas_city_codes に市区町村コード (5 桁) を並べると、その市区町村の地点だけにする (試すとき用)。 #}
{% set city_codes = var('hazard_areas_city_codes', []) %}

WITH building_cities AS (
    SELECT DISTINCT city_code FROM {{ ref('buildings_population_by_building') }}
),

buildings AS (
    SELECT
        gml_id AS point_id,
        'building' AS method,
        city_code,
        key_code,
        mesh_code,
        latitude,
        longitude,
        population_exact AS population,
        households_exact AS households,
        population_under_15,
        population_65_over,
        population_75_over
    FROM {{ ref('buildings_population_by_building') }}
),

-- 250m メッシュの南西の角。2 分の 1・4 分の 1 の区画の番号は 1〜4 で、北が +2・東が +1
meshes AS (
    SELECT
        *,
        (
            SUBSTR(mesh_code, 1, 2)::INT / 1.5
            + (SUBSTR(mesh_code, 5, 1)::INT + SUBSTR(mesh_code, 7, 1)::INT / 10) / 12
            + CASE WHEN SUBSTR(mesh_code, 9, 1)::INT >= 3 THEN 1 / 240 ELSE 0 END
            + CASE WHEN SUBSTR(mesh_code, 10, 1)::INT >= 3 THEN 1 / 480 ELSE 0 END
        ) AS south,
        (
            100 + SUBSTR(mesh_code, 3, 2)::INT
            + (SUBSTR(mesh_code, 6, 1)::INT + SUBSTR(mesh_code, 8, 1)::INT / 10) / 8
            + CASE WHEN SUBSTR(mesh_code, 9, 1)::INT IN (2, 4) THEN 1 / 160 ELSE 0 END
            + CASE WHEN SUBSTR(mesh_code, 10, 1)::INT IN (2, 4) THEN 1 / 320 ELSE 0 END
        ) AS west
    FROM {{ ref('stg_mesh_250m_counts') }}
),

grid AS (
    SELECT
        m.*,
        mesh_code || '_' || i || j AS point_id,
        south + (i + 0.5) / 1920 AS latitude,
        west + (j + 0.5) / 1280 AS longitude
    FROM meshes AS m, range(4) AS a (i), range(4) AS b (j)
),

located AS (
    SELECT g.*, s.key_code, s.city_code
    FROM grid AS g
    INNER JOIN {{ ref('stg_small_area') }} AS s
        ON ST_Intersects(s.geometry, ST_Point(g.longitude, g.latitude))
{% if city_codes | length > 0 %}
    WHERE g.mesh_code IN (
        SELECT DISTINCT mesh_code FROM grid AS g2
        INNER JOIN {{ ref('stg_small_area') }} AS s2
            ON s2.city_code IN ({% for c in city_codes %}'{{ c }}'{% if not loop.last %}, {% endif %}{% endfor %})
           AND ST_Intersects(s2.geometry, ST_Point(g2.longitude, g2.latitude))
    )
{% endif %}
),

mesh_points AS (
    SELECT
        point_id,
        'mesh_250m' AS method,
        city_code,
        key_code,
        mesh_code,
        latitude,
        longitude,
        population / n AS population,
        households / n AS households,
        population_under_15 / n AS population_under_15,
        population_65_over / n AS population_65_over,
        population_75_over / n AS population_75_over
    FROM (SELECT *, COUNT(*) OVER (PARTITION BY mesh_code) AS n FROM located)
    WHERE city_code NOT IN (SELECT city_code FROM building_cities)
)

SELECT * FROM (
    SELECT * FROM buildings
    UNION ALL
    SELECT * FROM mesh_points
)
{% if city_codes | length > 0 %}
WHERE city_code IN ({% for c in city_codes %}'{{ c }}'{% if not loop.last %}, {% endif %}{% endfor %})
{% endif %}
