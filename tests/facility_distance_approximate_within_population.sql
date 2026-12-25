{# facility_distance の表で、最寄りの施設の位置が粗い人口は全体の人口以下で、食料品店では 0。 #}
SELECT *
FROM {{ ref('facility_distance_population_by_mesh_250m') }}
WHERE population_approximate_location > population + 0.01
   OR (facility_type = 'food_store' AND population_approximate_location > 0)
