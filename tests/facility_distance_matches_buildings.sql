{# facility_distance の市区町村の表の人口は、施設の種類ごとに、建物ごとの推計の人口の合計に一致する
   (距離を測った都道府県の中で)。 #}
WITH buildings AS (
    SELECT LEFT(key_code, 5) AS city_code, SUM(population_exact) AS population
    FROM {{ ref('buildings_population_by_building') }}
    WHERE year = {{ var('buildings_reference_year') }}
    GROUP BY ALL
)
SELECT f.city_code, f.facility_type, f.population, b.population AS building_population
FROM {{ ref('facility_distance_population_by_city') }} AS f
INNER JOIN buildings AS b USING (city_code)
WHERE ABS(f.population - b.population) > 0.001 * b.population + 1
