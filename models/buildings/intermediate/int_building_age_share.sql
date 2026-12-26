{# 町丁・字等 × 建物の区分 (building_group) ごとの、男女・5 歳階級 (band 0 = 0〜4 歳 … 15 = 75 歳以上) の人口の割合。

   町丁・字等の男女・5 歳階級別人口 (国勢調査の年 year ごと) を、町丁・字等の建物の区分ごとの人口 (int_building_population)
   に反復比例調整で分ける (ipf_by_building_group)。
   町丁・字等に年齢の内訳が無いときは、市区町村の割合を使う。

   share は区分の人口に対する割合 (区分ごとに足すと 1)。町丁・字等の区分の人口に掛けて足すと、町丁・字等の男女・年齢別人口になる。 #}

WITH group_population AS MATERIALIZED (
    SELECT p.year, b.key_code, b.building_group, SUM(p.population) AS population
    FROM {{ ref('int_building_population') }} AS p
    INNER JOIN {{ ref('int_buildings') }} AS b USING (gml_id, key_code)
    GROUP BY ALL
    HAVING SUM(p.population) > 0
),

area AS MATERIALIZED (
    SELECT year, key_code, SUM(population) AS population
    FROM group_population
    GROUP BY year, key_code
),

age AS MATERIALIZED (
    SELECT x.year, x.key_code, t.sex_code || '_' || t.band AS cell, t.band, SUM(t.population * x.share) AS population
    FROM {{ ref('stg_small_area_age_by_year') }} AS t
    INNER JOIN {{ ref('stg_small_area_crosswalk') }} AS x USING (year, area_code)
    SEMI JOIN area AS a ON x.year = a.year AND x.key_code = a.key_code
    GROUP BY ALL
),

city_age AS MATERIALIZED (
    SELECT year, LEFT(key_code, 5) AS city_code, cell, band, SUM(population) AS population
    FROM age
    GROUP BY ALL
),

cell AS MATERIALIZED (
    SELECT DISTINCT cell, band FROM city_age
),

-- 町丁・字等の男女・年齢の割合 (内訳が無ければ市区町村の割合)
area_share AS MATERIALIZED (
    SELECT
        a.year,
        a.key_code,
        c.cell,
        c.band,
        COALESCE(
            g.population / NULLIF(SUM(g.population) OVER (PARTITION BY a.year, a.key_code), 0),
            ca.population / NULLIF(SUM(ca.population) OVER (PARTITION BY a.year, a.key_code), 0)
        ) AS share
    FROM area AS a
    CROSS JOIN cell AS c
    LEFT JOIN age AS g ON a.year = g.year AND a.key_code = g.key_code AND c.cell = g.cell
    LEFT JOIN city_age AS ca ON a.year = ca.year AND LEFT(a.key_code, 5) = ca.city_code AND c.cell = ca.cell
),

-- 合わせる先: 町丁・字等の男女・年齢の人口 (建物の人口の合計に合わせた値) と、区分ごとの人口
target AS MATERIALIZED (
    SELECT s.year, s.key_code, s.cell, s.band, COALESCE(s.share, 0) * a.population AS population
    FROM area_share AS s
    INNER JOIN area AS a USING (year, key_code)
),

grid AS MATERIALIZED (
    SELECT
        g.year,
        g.key_code,
        g.building_group,
        'age' AS variable,
        t.cell AS category,
        t.band,
        g.population AS group_total,
        t.population AS cell_total
    FROM group_population AS g
    INNER JOIN target AS t USING (year, key_code)
),

{{ ipf_by_building_group('grid', var('buildings_age_outer_iterations'), var('buildings_age_inner_iterations')) }}

SELECT
    year,
    key_code,
    building_group,
    SPLIT_PART(category, '_', 1) AS sex_code,
    band,
    value / group_total AS share
FROM fitted
