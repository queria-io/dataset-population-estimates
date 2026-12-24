{# 町丁・字等別の将来推計人口。推計の手順は int_small_area_cohort に書く。 #}
WITH area AS (
    SELECT
        key_code,
        ANY_VALUE(city_code) AS city_code,
        ANY_VALUE(prefecture) AS prefecture,
        ANY_VALUE(city_and_county) AS city_and_county,
        ANY_VALUE(area_name) AS area_name,
        SUM(population)::BIGINT AS population_2020
    FROM {{ ref('stg_small_area') }}
    GROUP BY key_code
)

SELECT
    a.key_code,
    a.city_code,
    a.prefecture,
    a.city_and_county,
    a.area_name,
    e.year,
    ROUND(SUM(e.population), 1) AS population,
    SUM(e.population) AS population_exact,
    ROUND(SUM(e.population) FILTER (WHERE e.band < 3), 1) AS population_under_15,
    ROUND(SUM(e.population) FILTER (WHERE e.band BETWEEN 3 AND 12), 1) AS population_15_64,
    ROUND(SUM(e.population) FILTER (WHERE e.band >= 13), 1) AS population_65_over,
    ROUND(SUM(e.population) FILTER (WHERE e.band = 15), 1) AS population_75_over,
    a.population_2020
FROM {{ ref('int_small_area_cohort') }} AS e
INNER JOIN area AS a ON e.key_code = a.key_code
WHERE e.year > 2020
GROUP BY a.key_code, a.city_code, a.prefecture, a.city_and_county, a.area_name, a.population_2020, e.year
ORDER BY a.key_code, e.year
