{# 町丁・字等 × 建物の区分 (building_group) ごとの、年齢 4 区分の人口の割合。

   町丁・字等の男女・5 歳階級別人口 (令和2年国勢調査) を、町丁・字等の建物の区分ごとの人口 (int_building_population)
   に分ける。区分ごとの年齢の構成の目安 (全国で 1 つ) から始め、町丁・字等の男女・年齢の人口と、区分ごとの人口の
   両方に合うように交互に合わせる (反復比例調整)。全国の目安は合わせた結果から作り直し、これを繰り返す。
   町丁・字等に年齢の内訳が無いときは、市区町村の割合を使う。

   share_* は区分の人口に対する割合。町丁・字等の区分の人口に掛けて足すと、町丁・字等の年齢別人口になる。 #}
{% set outer = var('buildings_age_outer_iterations') %}
{% set inner = var('buildings_age_inner_iterations') %}

WITH group_population AS MATERIALIZED (
    SELECT b.key_code, b.building_group, SUM(p.population) AS population
    FROM {{ ref('int_building_population') }} AS p
    INNER JOIN {{ ref('int_buildings') }} AS b USING (gml_id, key_code)
    GROUP BY ALL
    HAVING SUM(p.population) > 0
),

area AS MATERIALIZED (
    SELECT key_code, SUM(population) AS population
    FROM group_population
    GROUP BY key_code
),

age AS MATERIALIZED (
    SELECT key_code, sex_code || '_' || band AS cell, band, SUM(population) AS population
    FROM {{ ref('stg_small_area_age') }}
    WHERE key_code IN (SELECT key_code FROM area)
    GROUP BY ALL
),

city_age AS MATERIALIZED (
    SELECT LEFT(key_code, 5) AS city_code, cell, band, SUM(population) AS population
    FROM age
    GROUP BY ALL
),

cell AS MATERIALIZED (
    SELECT DISTINCT cell, band FROM city_age
),

-- 町丁・字等の男女・年齢の割合 (内訳が無ければ市区町村の割合)
area_share AS MATERIALIZED (
    SELECT
        a.key_code,
        c.cell,
        c.band,
        COALESCE(
            g.population / NULLIF(SUM(g.population) OVER (PARTITION BY a.key_code), 0),
            ca.population / NULLIF(SUM(ca.population) OVER (PARTITION BY a.key_code), 0)
        ) AS share
    FROM area AS a
    CROSS JOIN cell AS c
    LEFT JOIN age AS g ON a.key_code = g.key_code AND c.cell = g.cell
    LEFT JOIN city_age AS ca ON LEFT(a.key_code, 5) = ca.city_code AND c.cell = ca.cell
),

-- 合わせる先: 町丁・字等の男女・年齢の人口 (建物の人口の合計に合わせた値) と、区分ごとの人口
target AS MATERIALIZED (
    SELECT s.key_code, s.cell, s.band, COALESCE(s.share, 0) * a.population AS population
    FROM area_share AS s
    INNER JOIN area AS a USING (key_code)
),

grid AS MATERIALIZED (
    SELECT g.key_code, g.building_group, g.population AS group_population, t.cell, t.band, t.population AS cell_population
    FROM group_population AS g
    INNER JOIN target AS t USING (key_code)
),

-- 区分ごとの年齢の構成の目安の初め: 区分の人口で重み付けした、町丁・字等の割合の平均
profile_0 AS MATERIALIZED (
    SELECT building_group, cell, SUM(group_population * cell_share) / SUM(group_population) AS weight
    FROM (
        SELECT *, cell_population / NULLIF(SUM(cell_population) OVER (PARTITION BY key_code, building_group), 0) AS cell_share
        FROM grid
    )
    GROUP BY building_group, cell
),
{% for o in range(outer) %}
fit_{{ o }}_0 AS MATERIALIZED (
    SELECT
        g.*,
        g.group_population * p.weight / SUM(p.weight) OVER (PARTITION BY g.key_code, g.building_group) AS value
    FROM grid AS g
    INNER JOIN profile_{{ o }} AS p USING (building_group, cell)
),
{% for i in range(inner) %}
fit_{{ o }}_{{ i }}_cell AS MATERIALIZED (
    SELECT * REPLACE (
        COALESCE(value * cell_population / NULLIF(SUM(value) OVER (PARTITION BY key_code, cell), 0), 0) AS value
    )
    FROM fit_{{ o }}_{{ i }}
),

fit_{{ o }}_{{ i + 1 }} AS MATERIALIZED (
    SELECT * REPLACE (
        COALESCE(value * group_population / NULLIF(SUM(value) OVER (PARTITION BY key_code, building_group), 0), 0) AS value
    )
    FROM fit_{{ o }}_{{ i }}_cell
),
{% endfor %}
profile_{{ o + 1 }} AS MATERIALIZED (
    SELECT building_group, cell, SUM(value) / SUM(SUM(value)) OVER (PARTITION BY building_group) AS weight
    FROM fit_{{ o }}_{{ inner }}
    GROUP BY building_group, cell
),
{% endfor %}

fitted AS MATERIALIZED (
    SELECT * FROM fit_{{ outer - 1 }}_{{ inner }}
)

SELECT
    key_code,
    building_group,
    SUM(value) FILTER (WHERE band <= 2) / ANY_VALUE(group_population) AS share_under_15,
    SUM(value) FILTER (WHERE band BETWEEN 3 AND 12) / ANY_VALUE(group_population) AS share_15_64,
    SUM(value) FILTER (WHERE band >= 13) / ANY_VALUE(group_population) AS share_65_over,
    SUM(value) FILTER (WHERE band = 15) / ANY_VALUE(group_population) AS share_75_over
FROM fitted
GROUP BY key_code, building_group
