{# future_population.small_area_future を市区町村ごとに合計すると、2020 年に対する比が
   元の将来推計人口の比に一致すること。 #}
WITH estimated AS (
    SELECT city_code, year, SUM(population_exact) / NULLIF(SUM(population_2020), 0) AS ratio
    FROM {{ ref('small_area_future') }}
    GROUP BY city_code, year
)

SELECT e.city_code, e.year, e.ratio, f.population / NULLIF(b.population, 0) AS expected
FROM estimated AS e
INNER JOIN {{ ref('raw_future_population') }} AS f ON e.city_code = f.city_code AND e.year = f.year
INNER JOIN {{ ref('raw_future_population') }} AS b ON e.city_code = b.city_code AND b.year = 2020
WHERE ABS(e.ratio - f.population / NULLIF(b.population, 0)) > 1e-9
