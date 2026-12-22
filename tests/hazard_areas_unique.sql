{# hazard_areas の町丁・字等の表は 町丁・字等 × 区域の種類 × 区分で 1 行。 #}
SELECT key_code, hazard_type, class, COUNT(*) AS n
FROM {{ ref('hazard_areas_population_by_small_area') }}
GROUP BY ALL
HAVING COUNT(*) > 1
