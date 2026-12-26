{# 建物 1 棟ごとの世帯数と人口の推計 (作り方は int_building_estimate)。
   推計人口が 10 人未満の建物 (0 人は除く) と、差し引きで値が出ないように足した建物 (int_building_suppression) は、
   行・ID・位置を残し、人数が分かる列を NULL にする。 #}
{%- set values = [
    'households', 'population', 'households_exact', 'population_exact',
    'population_under_15', 'population_15_64', 'population_65_over', 'population_75_over',
    'households_one_person', 'households_with_65_over',
] %}
SELECT
    e.* REPLACE (
        {%- for c in values %}
        CASE WHEN s.gml_id IS NULL THEN e.{{ c }} END AS {{ c }}{{ ',' if not loop.last }}
        {%- endfor %}
    ),
    s.gml_id IS NOT NULL AS suppressed
FROM {{ ref('int_building_estimate') }} AS e
LEFT JOIN {{ ref('int_building_suppression') }} AS s USING (year, gml_id)
ORDER BY e.year, e.city_code, e.key_code, e.gml_id
