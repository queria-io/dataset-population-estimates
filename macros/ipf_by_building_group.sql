{#- 町丁・字等の区分 (category) ごとの数を、町丁・字等の建物の区分 (building_group) に分ける反復比例調整の CTE を返す。
    grid は year, key_code, building_group, variable, category, group_total (区分の合計), cell_total (町丁・字等の区分の数) の列を持つ CTE。
    variable ごとに別々に合わせる。区分ごとの構成の目安 (年ごとに全国で 1 つ) から始め、町丁・字等ごとに category の数と
    building_group の合計に交互に合わせる (inner 回)。目安を合わせた結果から作り直し、outer 回繰り返す。
    最後の CTE は fitted で、value が合わせた数。 -#}
{% macro ipf_by_building_group(grid, outer, inner) %}
profile_0 AS MATERIALIZED (
    SELECT year, variable, building_group, category, SUM(group_total * cell_share) / SUM(group_total) AS weight
    FROM (
        SELECT *, cell_total / NULLIF(SUM(cell_total) OVER (PARTITION BY year, key_code, variable, building_group), 0) AS cell_share
        FROM {{ grid }}
    )
    GROUP BY year, variable, building_group, category
),
{% for o in range(outer) %}
fit_{{ o }}_0 AS MATERIALIZED (
    SELECT
        g.*,
        g.group_total * p.weight / SUM(p.weight) OVER (PARTITION BY g.year, g.key_code, g.variable, g.building_group) AS value
    FROM {{ grid }} AS g
    INNER JOIN profile_{{ o }} AS p USING (year, variable, building_group, category)
),
{% for i in range(inner) %}
fit_{{ o }}_{{ i }}_cell AS MATERIALIZED (
    SELECT * REPLACE (
        COALESCE(value * cell_total / NULLIF(SUM(value) OVER (PARTITION BY year, key_code, variable, category), 0), 0) AS value
    )
    FROM fit_{{ o }}_{{ i }}
),

fit_{{ o }}_{{ i + 1 }} AS MATERIALIZED (
    SELECT * REPLACE (
        COALESCE(value * group_total / NULLIF(SUM(value) OVER (PARTITION BY year, key_code, variable, building_group), 0), 0) AS value
    )
    FROM fit_{{ o }}_{{ i }}_cell
),
{% endfor %}
profile_{{ o + 1 }} AS MATERIALIZED (
    SELECT year, variable, building_group, category, SUM(value) / SUM(SUM(value)) OVER (PARTITION BY year, variable, building_group) AS weight
    FROM fit_{{ o }}_{{ inner }}
    GROUP BY year, variable, building_group, category
),
{% endfor %}

fitted AS MATERIALIZED (
    SELECT * FROM fit_{{ outer - 1 }}_{{ inner }}
)
{% endmacro %}
