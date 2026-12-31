{# 250m メッシュ別・世帯の年間収入階級別の世帯数。町丁・字等 × メッシュ × 所有の関係の世帯数 (int_small_area_mesh_tenure) に、
   町丁・字等別の推計と同じ市区町村の年収分布 (city_income_share) を掛けて足す。
   一般世帯数を丸めて 0 になるメッシュは行を作らない。 #}
WITH mesh_tenure AS (
    SELECT LEFT(key_code, 5) AS city_code, mesh_code, tenure_group, SUM(households) AS households
    FROM {{ ref('int_small_area_mesh_tenure') }}
    GROUP BY ALL
),

estimated AS (
    SELECT m.mesh_code, s.income_class_code, SUM(m.households * s.share) AS households
    FROM mesh_tenure AS m
    INNER JOIN {{ ref('city_income_share') }} AS s USING (city_code, tenure_group)
    GROUP BY ALL
),

classes AS (
    SELECT DISTINCT income_class_code, income_class, income_lower, income_upper
    FROM {{ ref('stg_housing_survey') }}
)

SELECT
    e.mesh_code,
    LEFT(e.mesh_code, 4) AS mesh_80km_code,
    e.income_class_code,
    c.income_class,
    c.income_lower,
    c.income_upper,
    ROUND(e.households, 3) AS households,
    ROUND(SUM(e.households) OVER mesh, 1) AS general_households,
    ROUND(e.households / SUM(e.households) OVER mesh, 4) AS households_share
FROM estimated AS e
INNER JOIN classes AS c USING (income_class_code)
WINDOW mesh AS (PARTITION BY e.mesh_code)
QUALIFY ROUND(SUM(e.households) OVER mesh, 1) > 0
ORDER BY e.mesh_code, e.income_class_code
