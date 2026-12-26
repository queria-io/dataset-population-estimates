{# 町丁・字等 × 建物の区分 (building_group) ごとの、世帯の型 (stg_small_area_household_type の variable・category) の割合。

   町丁・字等の一般世帯数の内訳 (国勢調査の年 year ごと) を、町丁・字等の建物の区分ごとの世帯数 (int_building_population)
   に反復比例調整で分ける (ipf_by_building_group)。variable ごとに別々に分ける。
   町丁・字等に内訳が無い (秘匿などで一般世帯数が 0) ときは、市区町村の割合を使う。

   share は区分の世帯数に対する割合 (variable ごとに足すと 1)。 #}

WITH group_households AS MATERIALIZED (
    SELECT p.year, b.key_code, b.building_group, SUM(p.households) AS households
    FROM {{ ref('int_building_population') }} AS p
    INNER JOIN {{ ref('int_buildings') }} AS b USING (gml_id, key_code)
    GROUP BY ALL
    HAVING SUM(p.households) > 0
),

area AS MATERIALIZED (
    SELECT year, key_code, SUM(households) AS households
    FROM group_households
    GROUP BY year, key_code
),

household_type AS MATERIALIZED (
    SELECT x.year, x.key_code, t.variable, t.category, SUM(GREATEST(t.households, 0) * x.share) AS households
    FROM {{ ref('stg_small_area_household_type') }} AS t
    INNER JOIN {{ ref('stg_small_area_crosswalk') }} AS x USING (year, area_code)
    SEMI JOIN area AS a ON x.year = a.year AND x.key_code = a.key_code
    GROUP BY ALL
),

city_type AS MATERIALIZED (
    SELECT year, LEFT(key_code, 5) AS city_code, variable, category, SUM(households) AS households
    FROM household_type
    GROUP BY ALL
),

cell AS MATERIALIZED (
    SELECT DISTINCT variable, category FROM city_type
),

-- 町丁・字等の世帯の型の割合 (内訳が無ければ市区町村の割合) × 建物の世帯数の合計
target AS MATERIALIZED (
    SELECT
        a.year,
        a.key_code,
        c.variable,
        c.category,
        a.households * COALESCE(
            h.households / NULLIF(SUM(h.households) OVER (PARTITION BY a.year, a.key_code, c.variable), 0),
            ct.households / NULLIF(SUM(ct.households) OVER (PARTITION BY a.year, a.key_code, c.variable), 0),
            0
        ) AS households
    FROM area AS a
    CROSS JOIN cell AS c
    LEFT JOIN household_type AS h ON a.year = h.year AND a.key_code = h.key_code AND c.variable = h.variable AND c.category = h.category
    LEFT JOIN city_type AS ct ON a.year = ct.year AND LEFT(a.key_code, 5) = ct.city_code AND c.variable = ct.variable AND c.category = ct.category
),

grid AS MATERIALIZED (
    SELECT
        g.year,
        g.key_code,
        g.building_group,
        t.variable,
        t.category,
        g.households AS group_total,
        t.households AS cell_total
    FROM group_households AS g
    INNER JOIN target AS t USING (year, key_code)
),

{{ ipf_by_building_group('grid', var('buildings_household_outer_iterations'), var('buildings_household_inner_iterations')) }}

SELECT
    year,
    key_code,
    building_group,
    variable,
    category,
    value / group_total AS share
FROM fitted
