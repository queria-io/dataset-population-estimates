{# 町丁・字等 × 産業大分類の従業者数 (令和3年経済センサス‐活動調査)。

   経済センサスの町丁・大字と国勢調査の町丁・字等はコードが違うので、市区町村の中で名前で照合する。
   1. 同じ名前。2. 丁目を除くと同じ名前。3. 国勢調査の名前が経済センサスの名前で始まる (大字の中の字)。先の段で照合できれば後の段は使わない
   1 つの町丁・大字が複数の町丁・字等に対応するときは、1km メッシュから見込んだ従業者数の割合で分ける。
   照合できない町丁・大字の従業者数は、市区町村ごとに足して、どの町丁・大字とも照合できなかった町丁・字等
   (無ければ市区町村の全部) に同じ割合で配る。 #}
WITH area AS (
    SELECT key_code, city_code, mesh_employees + 0.001 AS weight, {{ town_name('area_name') }} AS name
    FROM {{ ref('int_small_area_mesh_employees') }}
),

town AS (
    SELECT area_code, city_code, {{ town_name('ANY_VALUE(town_name)') }} AS name
    FROM {{ ref('stg_town_employees') }}
    GROUP BY area_code, city_code
),

candidate AS (
    SELECT t.area_code, a.key_code, 1 AS step
    FROM town AS t INNER JOIN area AS a ON a.city_code = t.city_code AND a.name = t.name
    UNION ALL
    SELECT t.area_code, a.key_code, 2
    FROM town AS t INNER JOIN area AS a
        ON a.city_code = t.city_code AND REGEXP_REPLACE(a.name, '[0-9]+丁目$', '') = REGEXP_REPLACE(t.name, '[0-9]+丁目$', '')
    UNION ALL
    SELECT t.area_code, a.key_code, 3
    FROM town AS t INNER JOIN area AS a ON a.city_code = t.city_code AND STARTS_WITH(a.name, t.name)
),

linked AS (
    SELECT area_code, key_code
    FROM candidate
    QUALIFY step = MIN(step) OVER (PARTITION BY area_code)
),

linked_share AS (
    SELECT l.area_code, l.key_code, a.weight / SUM(a.weight) OVER (PARTITION BY l.area_code) AS share
    FROM linked AS l
    INNER JOIN area AS a ON a.key_code = l.key_code
),

rest AS (
    SELECT city_code, industry_code, SUM(employees) AS employees
    FROM {{ ref('stg_town_employees') }}
    WHERE area_code NOT IN (SELECT area_code FROM linked)
    GROUP BY ALL
),

rest_area AS (
    SELECT *, key_code NOT IN (SELECT key_code FROM linked) AS is_open
    FROM area
    QUALIFY is_open OR NOT BOOL_OR(is_open) OVER (PARTITION BY city_code)
),

allocated AS (
    SELECT s.key_code, t.industry_code, t.employees * s.share AS employees
    FROM {{ ref('stg_town_employees') }} AS t
    INNER JOIN linked_share AS s ON s.area_code = t.area_code
    UNION ALL
    SELECT a.key_code, r.industry_code, r.employees * a.weight / SUM(a.weight) OVER (PARTITION BY a.city_code, r.industry_code)
    FROM rest AS r
    INNER JOIN rest_area AS a ON a.city_code = r.city_code
)

SELECT d.key_code, a.city_code, d.industry_code, SUM(d.employees) AS employees
FROM allocated AS d
INNER JOIN area AS a ON a.key_code = d.key_code
GROUP BY ALL
