{{ config(database='scratch') }}
{# 公開の表 (buildings_population_by_building) で 1 棟の人数を出さない建物。
   1. 推計人口が 0 より多く 10 人未満の建物。
   2. 公開する合計から差し引いて 1 棟の値が出ないよう、隠す建物が 1 棟だけの組には、
      人口のいちばん少ない隠していない建物を 1 棟足す。組は 町丁・字等 × 建物の種類 → 町丁・字等 → 250m メッシュ → 町丁・字等 → 250m メッシュ → 町丁・字等 の順 (足した建物で別の組が 1 棟になるのを直すため繰り返す)。
      町丁・字等と 250m メッシュの合計は、ほかの公開の表と国勢調査で知られるため。 #}
{%- set steps = [['key_code', 'building_class'], ['key_code'], ['mesh_code'], ['key_code'], ['mesh_code'], ['key_code']] %}

WITH step_0 AS (
    SELECT
        year,
        gml_id,
        key_code,
        mesh_code,
        building_class,
        population_exact AS population,
        population_exact > 0 AND population_exact < {{ var('buildings_suppression_population') }} AS suppressed,
        population_exact > 0 AND population_exact < {{ var('buildings_suppression_population') }} AS below_threshold
    FROM {{ ref('int_building_estimate') }}
)
{%- for cols in steps %},

step_{{ loop.index }} AS (
    SELECT
        * REPLACE (
            suppressed OR (
                COUNT(*) FILTER (WHERE suppressed) OVER (PARTITION BY year, {{ cols | join(', ') }}) = 1
                AND NOT suppressed
                AND population > 0
                AND ROW_NUMBER() OVER (
                    PARTITION BY year, {{ cols | join(', ') }}, NOT suppressed AND population > 0
                    ORDER BY population, gml_id
                ) = 1
            ) AS suppressed
        )
    FROM step_{{ loop.index0 }}
)
{%- endfor %}

SELECT year, gml_id, below_threshold
FROM step_{{ steps | length }}
WHERE suppressed
