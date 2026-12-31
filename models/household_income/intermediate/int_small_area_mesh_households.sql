{{ config(database='scratch') }}
{# 町丁・字等 × 250m メッシュ × 建物の種類 (building_type) ごとの世帯数 (2020 年)。
   建物ごとの推計世帯数を足し、250m メッシュの一般世帯数 (国勢調査。公表に無いメッシュは 0) と町丁・字等の建物の種類ごとの世帯数に、
   交互に合わせる (最後は町丁・字等)。メモリを減らすため、int_small_area_mesh_tenure と別のテーブルにする。 #}
WITH mesh_census AS (
    SELECT mesh_code, households FROM {{ ref('stg_mesh_250m_households') }}
),

place_0 AS (
    SELECT
        key_code,
        mesh_code,
        CASE WHEN building_group LIKE 'detached%' THEN 'detached' ELSE building_group END AS building_type,
        SUM(households_exact) AS households
    FROM {{ ref('int_building_estimate') }}
    WHERE year = {{ var('buildings_reference_year') }} AND households_exact > 0
    GROUP BY ALL
),

type_total AS (
    SELECT key_code, building_type, SUM(households) AS households FROM place_0 GROUP BY ALL
),

{% for i in range(var('household_income_mesh_iterations')) %}
place_{{ i }}_mesh AS (
    SELECT p.* REPLACE (
        p.households * LEAST(GREATEST(
            COALESCE(m.households, 0) / SUM(p.households) OVER (PARTITION BY p.mesh_code),
        0.25), 4.0) AS households
    )
    FROM place_{{ i }} AS p
    LEFT JOIN mesh_census AS m USING (mesh_code)
),

place_{{ i + 1 }} AS (
    SELECT p.* REPLACE (
        p.households * t.households / SUM(p.households) OVER (PARTITION BY p.key_code, p.building_type) AS households
    )
    FROM place_{{ i }}_mesh AS p
    INNER JOIN type_total AS t USING (key_code, building_type)
){{ ',' if not loop.last }}
{% endfor %}

SELECT key_code, mesh_code, building_type, households
FROM place_{{ var('household_income_mesh_iterations') }}
