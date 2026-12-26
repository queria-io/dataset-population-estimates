{# 町丁・字等 × 建物の区分 (building_group) ごとの、世帯の型の割合。
   buildings_population_by_building の households_exact に掛けると、建物ごとの世帯の型別の世帯数になる。 #}
SELECT
    year,
    key_code,
    LEFT(key_code, 5) AS city_code,
    building_group,
    variable,
    category,
    share
FROM {{ ref('int_building_household_share') }}
ORDER BY year, key_code, building_group, variable, category
