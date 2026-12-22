{#- 地点 (int_hazard_points) を units の列で束ね、区域の種類 × 区分ごとの人数と、束ねた単位の全体の人数を返す SELECT。
    区分 all は、その種類のどの区分かに入る地点の合計 (重なりは 1 回だけ数える)。 -#}
{% macro hazard_population(units) %}
WITH points AS (
    SELECT * FROM {{ ref('int_hazard_points') }}
),

totals AS (
    SELECT {{ units }}, method, SUM(population) AS total_population
    FROM points
    GROUP BY ALL
),

classified AS (
    SELECT p.*, z.hazard_type, c.class
    FROM points AS p
    INNER JOIN {{ ref('int_hazard_point_zones') }} AS z USING (point_id)
    INNER JOIN {{ ref('stg_hazard_classes') }} AS c USING (hazard_type, class_rank)
    UNION ALL
    SELECT p.*, z.hazard_type, 'all' AS class
    FROM points AS p
    INNER JOIN {{ ref('int_hazard_point_zones') }} AS z USING (point_id)
)

SELECT
    {{ units }},
    hazard_type,
    class,
    method,
    ROUND(SUM(population), 2) AS population,
    ROUND(SUM(households), 2) AS households,
    ROUND(SUM(population_under_15), 2) AS population_under_15,
    ROUND(SUM(population_65_over), 2) AS population_65_over,
    ROUND(SUM(population_75_over), 2) AS population_75_over,
    COUNT(*) FILTER (WHERE method = 'building') AS buildings,
    ROUND(SUM(population) / NULLIF(ANY_VALUE(t.total_population), 0), 4) AS population_share
FROM classified
INNER JOIN totals AS t USING ({{ units }}, method)
GROUP BY ALL
ORDER BY ALL
{% endmacro %}
