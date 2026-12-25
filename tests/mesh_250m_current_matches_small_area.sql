{# current_population.population_by_mesh_250m の全国の合計は、年ごとに population_by_small_area の合計と一致すること
   (メッシュの値を小数第1位に丸める分の差だけを許す)。 #}
WITH mesh AS (
    SELECT year, SUM(population) AS population, SUM(population_75_over) AS population_75_over
    FROM {{ ref('current_population_population_by_mesh_250m') }}
    GROUP BY year
),

small_area AS (
    SELECT year, SUM(population_exact) AS population, SUM(population_75_over) AS population_75_over
    FROM {{ ref('current_population_population_by_small_area') }}
    GROUP BY year
)

SELECT s.year, m.population, s.population AS expected
FROM small_area AS s
LEFT JOIN mesh AS m ON m.year = s.year
WHERE m.year IS NULL
    OR ABS(m.population - s.population) > 0.0001 * s.population
    OR ABS(m.population_75_over - s.population_75_over) > 0.0005 * s.population_75_over
