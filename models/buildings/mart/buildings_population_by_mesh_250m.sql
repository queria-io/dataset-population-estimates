{# 建物ごとの推計 (int_building_estimate) を、年 × 250m メッシュ (4 次メッシュの 2 分の 1) で足した表。
   駅から半径 500m のような範囲の人口は、1 棟の人数を隠した建物があるので、建物の表ではなくこの表で足す。
   メッシュの中で隠した建物が 1 棟だけにならないように int_building_suppression が建物を足しているので、ここでは隠さない。 #}
SELECT
    year,
    mesh_code,
    COUNT(*) AS buildings,
    COUNT(*) FILTER (WHERE population_exact > 0) AS populated_buildings,
    SUM(households_exact) AS households,
    SUM(population_exact) AS population,
    SUM(population_under_15) AS population_under_15,
    SUM(population_15_64) AS population_15_64,
    SUM(population_65_over) AS population_65_over,
    SUM(population_75_over) AS population_75_over
FROM {{ ref('int_building_estimate') }}
WHERE mesh_code IS NOT NULL
GROUP BY ALL
ORDER BY year, mesh_code
