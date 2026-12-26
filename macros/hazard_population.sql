{#- 建物ごとの推計 (buildings_population_by_building) を units の列で束ね、区域の種類 × 区分ごとの人数と、
    束ねた単位の全体の人口に対する割合を返す SELECT。
    区分 all は、その種類のどれかの区分に入る建物の合計 (重なりは 1 回だけ数える)。
    city_code は建物が入る町丁・字等の市区町村 (key_code の先頭 5 桁)。PLATEAU の建物の city_code は
    政令市の区でなく市のコードのことがあり、同じ町丁・字等に 2 つの city_code が混ざるので使わない。 -#}
{% macro hazard_population(units) %}
WITH buildings AS (
    SELECT * REPLACE (LEFT(key_code, 5) AS city_code) FROM {{ ref('buildings_population_by_building') }}
    WHERE year = {{ var('buildings_reference_year') }}
),

totals AS (
    SELECT {{ units }}, SUM(population_exact) AS total_population
    FROM buildings
    GROUP BY ALL
),

zones AS (
    SELECT z.gml_id, z.hazard_type, c.class
    FROM {{ ref('int_hazard_point_zones') }} AS z
    INNER JOIN {{ ref('stg_hazard_classes') }} AS c USING (hazard_type, class_rank)
    UNION ALL
    SELECT gml_id, hazard_type, 'all' AS class
    FROM {{ ref('int_hazard_point_zones') }}
)

SELECT
    {{ units }},
    z.hazard_type,
    z.class,
    ROUND(SUM(b.population_exact), 2) AS population,
    ROUND(SUM(b.households_exact), 2) AS households,
    ROUND(SUM(b.population_under_15), 2) AS population_under_15,
    ROUND(SUM(b.population_65_over), 2) AS population_65_over,
    ROUND(SUM(b.population_75_over), 2) AS population_75_over,
    COUNT(*) AS buildings,
    ROUND(SUM(b.population_exact) / NULLIF(ANY_VALUE(t.total_population), 0), 4) AS population_share
FROM zones AS z
INNER JOIN buildings AS b USING (gml_id)
INNER JOIN totals AS t USING ({{ units }})
GROUP BY ALL
ORDER BY ALL
{% endmacro %}
