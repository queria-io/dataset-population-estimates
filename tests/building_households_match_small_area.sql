{# buildings.population_by_building の世帯数を年 × 町丁・字等で足すと、国勢調査の住宅の建て方別の主世帯数の合計
   (令和2年の境界に移した値) に一致する。 #}
WITH estimate AS (
    SELECT year, key_code, SUM(households_exact) AS households
    FROM {{ ref('buildings_population_by_building') }}
    GROUP BY ALL
),

census AS (
    SELECT x.year, x.key_code, SUM(t.households * x.share) AS households
    FROM {{ ref('stg_small_area_building_type') }} AS t
    INNER JOIN {{ ref('stg_small_area_crosswalk') }} AS x USING (year, area_code)
    GROUP BY ALL
)

SELECT e.year, e.key_code, e.households, c.households AS census_households
FROM estimate AS e
INNER JOIN census AS c USING (year, key_code)
WHERE ABS(e.households - c.households) > 0.01
