{# 男女・年齢別の昼間人口を足すと、市区町村の公表昼間人口 (男女別、年齢の分からない人を含む) に一致する。
   すべての町丁・字等に 10 行がある。 #}
WITH estimated AS (
    SELECT city_code, sex_code, SUM(population) AS population
    FROM {{ ref('int_small_area_daytime_age') }}
    GROUP BY ALL
),

published AS (
    SELECT city_code, sex_code, SUM(population) AS population
    FROM {{ ref('stg_city_daytime') }}
    WHERE city_code IN (SELECT city_code FROM {{ ref('int_small_area_mesh_employees') }})
    GROUP BY ALL
)

SELECT city_code || ' ' || sex_code AS key
FROM published
LEFT JOIN estimated USING (city_code, sex_code)
WHERE published.population > 0 AND (estimated.population IS NULL OR ABS(estimated.population - published.population) > 0.5)
UNION ALL
SELECT key_code
FROM {{ ref('daytime_population_by_age_and_small_area') }}
GROUP BY key_code
HAVING COUNT(*) <> 10
