{# buildings.population_by_building の人口を町丁・字等で足すと、国勢調査の人口に一致する。
   PLATEAU の建物が 1 棟も無い町丁・字等は表に出ないので比べない。 #}
WITH estimate AS (
    SELECT key_code, SUM(population_exact) AS population
    FROM {{ ref('buildings_population_by_building') }}
    GROUP BY key_code
),

census AS (
    SELECT key_code, SUM(population) AS population
    FROM {{ ref('stg_small_area') }}
    GROUP BY key_code
)

SELECT e.key_code, e.population, c.population AS census_population
FROM estimate AS e
INNER JOIN census AS c ON e.key_code = c.key_code
WHERE ABS(e.population - c.population) > 0.01
