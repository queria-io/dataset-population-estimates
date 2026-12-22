{# 町丁・字等 × 建物の区分 (building_group) ごとの、世帯の型 (stg_small_area_household_type の variable・category) の割合。

   町丁・字等の一般世帯数の内訳 (令和2年国勢調査) を、町丁・字等の建物の区分ごとの世帯数 (int_building_population)
   に反復比例調整で分ける (ipf_by_building_group)。variable ごとに別々に分ける。
   町丁・字等に内訳が無い (秘匿などで一般世帯数が 0) ときは、市区町村の割合を使う。

   share は区分の世帯数に対する割合 (variable ごとに足すと 1)。 #}

WITH group_households AS MATERIALIZED (
    SELECT b.key_code, b.building_group, SUM(p.households) AS households
    FROM {{ ref('int_building_population') }} AS p
    INNER JOIN {{ ref('int_buildings') }} AS b USING (gml_id, key_code)
    GROUP BY ALL
    HAVING SUM(p.households) > 0
),

area AS MATERIALIZED (
    SELECT key_code, SUM(households) AS households
    FROM group_households
    GROUP BY key_code
),

household_type AS MATERIALIZED (
    SELECT key_code, variable, category, GREATEST(households, 0) AS households
    FROM {{ ref('stg_small_area_household_type') }}
    WHERE key_code IN (SELECT key_code FROM area)
),

city_type AS MATERIALIZED (
    SELECT LEFT(key_code, 5) AS city_code, variable, category, SUM(households) AS households
    FROM household_type
    GROUP BY ALL
),

cell AS MATERIALIZED (
    SELECT DISTINCT variable, category FROM city_type
),

-- 町丁・字等の世帯の型の割合 (内訳が無ければ市区町村の割合) × 建物の世帯数の合計
target AS MATERIALIZED (
    SELECT
        a.key_code,
        c.variable,
        c.category,
        a.households * COALESCE(
            h.households / NULLIF(SUM(h.households) OVER (PARTITION BY a.key_code, c.variable), 0),
            ct.households / NULLIF(SUM(ct.households) OVER (PARTITION BY a.key_code, c.variable), 0),
            0
        ) AS households
    FROM area AS a
    CROSS JOIN cell AS c
    LEFT JOIN household_type AS h ON a.key_code = h.key_code AND c.variable = h.variable AND c.category = h.category
    LEFT JOIN city_type AS ct ON LEFT(a.key_code, 5) = ct.city_code AND c.variable = ct.variable AND c.category = ct.category
),

grid AS MATERIALIZED (
    SELECT
        g.key_code,
        g.building_group,
        t.variable,
        t.category,
        g.households AS group_total,
        t.households AS cell_total
    FROM group_households AS g
    INNER JOIN target AS t USING (key_code)
),

{{ ipf_by_building_group('grid', var('buildings_household_outer_iterations'), var('buildings_household_inner_iterations')) }}

SELECT
    key_code,
    building_group,
    variable,
    category,
    value / group_total AS share
FROM fitted
