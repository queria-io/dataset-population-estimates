{# buildings.population_by_building は年 × 建物で 1 行。 #}
SELECT year, gml_id, COUNT(*) AS n
FROM {{ ref('buildings_population_by_building') }}
GROUP BY year, gml_id
HAVING COUNT(*) > 1
