{{ config(database='scratch') }}
{# 町丁・字等 × 250m メッシュ × 住宅の所有の関係 (tenure_group) ごとの一般世帯数 (2020 年)。
   町丁・字等 × 所有の関係で足すと int_small_area_tenure_households に一致する。

   1. 世帯の置き場所: 町丁・字等 × メッシュ × 建物の種類ごとの世帯数 (int_small_area_mesh_households)。
   2. 所有の関係: 町丁・字等の所有の関係別の世帯数を、建物の種類ごとの世帯数に反復比例調整で分ける。
      目安は、主世帯の 9 割以上が同じ建物の種類の町丁・字等 (全国) の所有の関係の割合。種類の分からない建物 (other) は全国の割合。
   3. 町丁・字等の中で同じ種類の建物は、どのメッシュでも所有の関係の割合が同じとみなし、1 と 2 を掛けて町丁・字等の世帯数に合わせる。
   建物に世帯の無い町丁・字等は、人口をメッシュに分ける割合 (int_small_area_mesh_resident_share) で全部の所有の関係を分ける。 #}
{% set year = var('buildings_reference_year') %}
WITH tenure AS (
    SELECT key_code, tenure_group, households
    FROM {{ ref('int_small_area_tenure_households') }}
    WHERE households > 0
),

type_total AS (
    SELECT key_code, building_type, SUM(households) AS households
    FROM {{ ref('int_small_area_mesh_households') }}
    GROUP BY ALL
),

census_type AS (
    SELECT
        area_code AS key_code,
        CASE WHEN building_class IN ('detached', 'apartment_1_2') THEN building_class ELSE 'apartment_3_over' END AS building_type,
        SUM(households) AS households
    FROM {{ ref('stg_small_area_building_type') }}
    WHERE year = {{ year }}
    GROUP BY ALL
),

pure_area AS (
    SELECT key_code, building_type
    FROM census_type
    QUALIFY households >= 0.9 * SUM(households) OVER (PARTITION BY key_code)
        AND SUM(households) OVER (PARTITION BY key_code) >= {{ var('buildings_pure_area_min_households') }}
),

profile AS (
    SELECT building_type, tenure_group, SUM(households) / SUM(SUM(households)) OVER (PARTITION BY building_type) AS weight
    FROM (
        SELECT p.building_type, t.tenure_group, t.households FROM pure_area AS p INNER JOIN tenure AS t USING (key_code)
        UNION ALL
        SELECT 'other', tenure_group, households FROM tenure
    )
    GROUP BY building_type, tenure_group
),

fit_0 AS (
    SELECT
        g.key_code,
        g.building_type,
        t.tenure_group,
        g.households AS type_households,
        t.households AS tenure_households,
        g.households * p.weight AS value
    FROM type_total AS g
    INNER JOIN tenure AS t USING (key_code)
    INNER JOIN profile AS p USING (building_type, tenure_group)
),

{% for i in range(var('household_income_tenure_iterations')) %}
fit_{{ i }}_tenure AS (
    SELECT * REPLACE (value * tenure_households / SUM(value) OVER (PARTITION BY key_code, tenure_group) AS value)
    FROM fit_{{ i }}
),

fit_{{ i + 1 }} AS (
    SELECT * REPLACE (value * type_households / SUM(value) OVER (PARTITION BY key_code, building_type) AS value)
    FROM fit_{{ i }}_tenure
),
{% endfor %}

placed AS (
    SELECT p.key_code, p.mesh_code, f.tenure_group, SUM(p.households * f.value / f.type_households) AS weight
    FROM {{ ref('int_small_area_mesh_households') }} AS p
    INNER JOIN fit_{{ var('household_income_tenure_iterations') }} AS f USING (key_code, building_type)
    GROUP BY ALL
    UNION ALL
    SELECT s.key_code, s.mesh_code, t.tenure_group, s.total
    FROM {{ ref('int_small_area_mesh_resident_share') }} AS s
    INNER JOIN tenure AS t USING (key_code)
    WHERE s.key_code NOT IN (SELECT key_code FROM type_total)
)

SELECT
    p.key_code,
    p.mesh_code,
    p.tenure_group,
    t.households * p.weight / SUM(p.weight) OVER (PARTITION BY p.key_code, p.tenure_group) AS households
FROM placed AS p
INNER JOIN tenure AS t USING (key_code, tenure_group)
