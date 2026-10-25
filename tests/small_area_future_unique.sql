{# future_population.small_area_future は町丁・字等 × 年で1行。 #}
SELECT key_code, year, COUNT(*) AS n
FROM {{ ref('small_area_future') }}
GROUP BY ALL
HAVING COUNT(*) > 1
