{# facility_distance の 250m メッシュの表は 市区町村 × メッシュ × 施設の種類で 1 行。 #}
SELECT city_code, mesh_code, facility_type, COUNT(*) AS n
FROM {{ ref('facility_distance_population_by_mesh_250m') }}
GROUP BY ALL
HAVING COUNT(*) > 1
