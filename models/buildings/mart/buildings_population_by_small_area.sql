{# 建物ごとの推計 (buildings_population_by_building) を、年 × 町丁・字等 × 建物の種類で足した表。
   町丁・字等は令和2年の境界。地図やグラフで町丁・字等の値を出すときに、建物の表を読まずに済ませる。 #}
SELECT
    p.year,
    LEFT(p.key_code, 5) AS city_code,
    p.key_code,
    s.city_and_county,
    s.area_name,
    p.building_class,
    COUNT(*) AS buildings,
    COUNT(*) FILTER (WHERE p.population_exact > 0) AS populated_buildings,
    SUM(p.households_exact) AS households,
    SUM(p.population_exact) AS population,
    SUM(p.population_under_15) AS population_under_15,
    SUM(p.population_15_64) AS population_15_64,
    SUM(p.population_65_over) AS population_65_over,
    SUM(p.population_75_over) AS population_75_over
FROM {{ ref('buildings_population_by_building') }} AS p
LEFT JOIN {{ ref('stg_small_area') }} AS s USING (key_code)
GROUP BY ALL
ORDER BY year, city_code, key_code, building_class
