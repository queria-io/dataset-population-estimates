{# current_population.population_by_mesh_250m は 250m メッシュ × 年で1行。 #}
SELECT mesh_code, year, COUNT(*) AS n
FROM {{ ref('current_population_population_by_mesh_250m') }}
GROUP BY ALL
HAVING COUNT(*) > 1
