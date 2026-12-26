{# 町丁・字等別の昼間人口と従業者数。昼間人口は男女・年齢別の推計 (int_small_area_daytime_age) の合計で、
   市区町村ごとに合計すると公表昼間人口 (A6107) に一致する。
   国勢調査の昼間人口が無い市区町村は夜間人口のまま。 #}
WITH daytime AS (
    SELECT key_code, SUM(population) AS population
    FROM {{ ref('int_small_area_daytime_age') }}
    GROUP BY key_code
),

estimated AS (
    SELECT
        a.*,
        CASE WHEN a.city_code IN (SELECT city_code FROM {{ ref('stg_city_daytime') }}) THEN COALESCE(d.population, 0) ELSE a.nighttime_population END AS daytime_population,
        COALESCE(e.employees, 0) AS employees
    FROM {{ ref('int_small_area_mesh_employees') }} AS a
    LEFT JOIN daytime AS d ON d.key_code = a.key_code
    LEFT JOIN {{ ref('int_small_area_employees') }} AS e ON e.key_code = a.key_code AND e.industry_code = 'AS'
)

SELECT
    key_code,
    city_code,
    prefecture,
    city_and_county,
    area_name,
    CAST(nighttime_population AS BIGINT) AS nighttime_population,
    CAST(ROUND(daytime_population) AS BIGINT) AS daytime_population,
    CASE
        WHEN nighttime_population > 0 THEN ROUND(daytime_population * 100.0 / nighttime_population, 1)
    END AS daytime_ratio,
    CAST(ROUND(daytime_population) AS BIGINT) - CAST(nighttime_population AS BIGINT) AS daytime_night_diff,
    ROUND(employees, 1) AS employees,
    daytime_population AS daytime_population_exact,
    geometry
FROM estimated
ORDER BY key_code
