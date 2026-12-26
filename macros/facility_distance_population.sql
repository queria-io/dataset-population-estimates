{#- 建物ごとの推計 (buildings_population_by_building) を units の列で束ね、施設の種類ごとに、
    最寄りの施設までの道路距離が 500m・1km を超える建物の人口を返す SELECT。
    道路で施設につながらない建物 (距離が NULL) は、どちらの距離も超えるものとして数える。
    population_approximate_location は、最寄りの施設の位置が町・大字・丁目までしか決まっていない建物の人口。
    city_code は建物が入る町丁・字等の市区町村 (key_code の先頭 5 桁)。 -#}
{% macro facility_distance_population(units) %}
WITH buildings AS (
    SELECT * REPLACE (LEFT(key_code, 5) AS city_code) FROM {{ ref('buildings_population_by_building') }}
    WHERE year = {{ var('buildings_reference_year') }}
),

distances AS (
    SELECT
        gml_id,
        key_code,
        'food_store' AS facility_type,
        food_store_distance_m AS distance_m,
        food_store_is_approximate AS is_approximate
    FROM {{ ref('int_facility_distance_by_building') }}
    UNION ALL
    SELECT gml_id, key_code, 'medical_institution', medical_institution_distance_m, medical_institution_is_approximate
    FROM {{ ref('int_facility_distance_by_building') }}
)

SELECT
    {{ units }},
    d.facility_type,
    ROUND(SUM(b.population_exact), 2) AS population,
    ROUND(SUM(b.population_65_over), 2) AS population_65_over,
    ROUND(SUM(b.population_75_over), 2) AS population_75_over,
{%- for limit in [500, 1000] %}
{%- for column in ['population_exact', 'population_65_over', 'population_75_over'] %}
    ROUND(COALESCE(SUM(b.{{ column }}) FILTER (WHERE COALESCE(d.distance_m, 'infinity') > {{ limit }}), 0), 2)
        AS {{ column | replace('_exact', '') }}_beyond_{{ limit }}m,
{%- endfor %}
{%- endfor %}
    ROUND(SUM(b.population_exact * d.distance_m) / NULLIF(SUM(b.population_exact) FILTER (WHERE d.distance_m IS NOT NULL), 0))
        AS mean_distance_m,
    ROUND(COALESCE(SUM(b.population_exact) FILTER (WHERE d.is_approximate), 0), 2) AS population_approximate_location
FROM distances AS d
INNER JOIN buildings AS b USING (gml_id, key_code)
GROUP BY ALL
ORDER BY ALL
{% endmacro %}
