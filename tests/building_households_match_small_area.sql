{# buildings.population_by_building の世帯数を町丁・字等で足すと、国勢調査の住宅の建て方別の主世帯数の合計に一致する。 #}
WITH estimate AS (
    SELECT key_code, SUM(households_exact) AS households
    FROM {{ ref('buildings_population_by_building') }}
    GROUP BY key_code
),

census AS (
    SELECT key_code, SUM(households) AS households
    FROM {{ ref('stg_small_area_building_type') }}
    GROUP BY key_code
)

SELECT e.key_code, e.households, c.households AS census_households
FROM estimate AS e
INNER JOIN census AS c ON e.key_code = c.key_code
WHERE ABS(e.households - c.households) > 0.01
