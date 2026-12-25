{# facility_distance の表で、1km を超える人口は 500m を超える人口以下、500m を超える人口は全体の人口以下。 #}
SELECT *
FROM {{ ref('facility_distance_population_by_mesh_250m') }}
WHERE population_beyond_1000m > population_beyond_500m + 0.01
   OR population_beyond_500m > population + 0.01
   OR population_65_over_beyond_1000m > population_65_over_beyond_500m + 0.01
   OR population_65_over_beyond_500m > population_65_over + 0.01
   OR population_75_over_beyond_1000m > population_75_over_beyond_500m + 0.01
   OR population_75_over_beyond_500m > population_75_over + 0.01
