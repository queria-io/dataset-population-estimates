{# 建物ごとの推計 (int_building_estimate) を、年 × 町丁・字等 × 建物の種類で足した表。
   町丁・字等は令和2年の境界。地図やグラフで町丁・字等の値を出すときに、建物の表を読まずに済ませる。
   建物の表で人数を隠した建物 (int_building_suppression) が 1 棟だけ入る行は、差し引きでその値が出るので人数の列を NULL にする。
   町丁・字等の中で NULL の行が 1 つだけになるときは、隠した建物を含むほかの行のうち人口のいちばん少ない行も NULL にする
   (町丁・字等の合計は国勢調査で知られるため)。 #}
{%- set values = [
    'households', 'population', 'population_under_15', 'population_15_64', 'population_65_over', 'population_75_over',
] %}

WITH cell AS (
    SELECT
        p.year,
        p.key_code,
        p.building_class,
        COUNT(*) AS buildings,
        COUNT(*) FILTER (WHERE p.population_exact > 0) AS populated_buildings,
        COUNT(s.gml_id) AS suppressed_buildings,
        SUM(p.households_exact) AS households,
        SUM(p.population_exact) AS population,
        SUM(p.population_under_15) AS population_under_15,
        SUM(p.population_15_64) AS population_15_64,
        SUM(p.population_65_over) AS population_65_over,
        SUM(p.population_75_over) AS population_75_over
    FROM {{ ref('int_building_estimate') }} AS p
    LEFT JOIN {{ ref('int_building_suppression') }} AS s USING (year, gml_id)
    GROUP BY ALL
),

flagged AS (
    SELECT
        *,
        suppressed_buildings = 1 AS hidden,
        COUNT(*) FILTER (WHERE suppressed_buildings = 1) OVER (PARTITION BY year, key_code) = 1
            AND suppressed_buildings > 1
            AND ROW_NUMBER() OVER (
                PARTITION BY year, key_code, suppressed_buildings > 1
                ORDER BY population, building_class
            ) = 1 AS complement
    FROM cell
)

SELECT
    f.year,
    LEFT(f.key_code, 5) AS city_code,
    f.key_code,
    s.city_and_county,
    s.area_name,
    f.building_class,
    f.buildings,
    f.populated_buildings,
    f.suppressed_buildings,
    {%- for c in values %}
    CASE WHEN NOT (f.hidden OR f.complement) THEN f.{{ c }} END AS {{ c }},
    {%- endfor %}
    f.hidden OR f.complement AS suppressed
FROM flagged AS f
LEFT JOIN {{ ref('stg_small_area') }} AS s USING (key_code)
ORDER BY year, city_code, key_code, building_class
