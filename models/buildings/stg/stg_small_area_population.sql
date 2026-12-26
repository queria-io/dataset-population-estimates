{# 町丁・字等の人口 (令和2年・令和7年国勢調査)。令和2年は境界データの人口、令和7年は小地域の人口と世帯の表から読む。
   area_code はその年の町丁・字等のコード。令和2年の境界へは stg_small_area_crosswalk で移す。 #}
SELECT 2020 AS year, key_code AS area_code, population
FROM e_stat.boundary.small_area_boundaries
WHERE LENGTH(key_code) IN (9, 11)

UNION ALL

SELECT 2025 AS year, area_code, population
FROM e_stat.census.population_and_households_by_small_area_2025
WHERE area_level IN ('small_area', 'small_area_detail')
