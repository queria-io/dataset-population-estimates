{# current_population.population_by_small_area は町丁・字等 × 年で1行。 #}
SELECT key_code, year, COUNT(*) AS n
FROM {{ ref('current_population_population_by_small_area') }}
GROUP BY ALL
HAVING COUNT(*) > 1
