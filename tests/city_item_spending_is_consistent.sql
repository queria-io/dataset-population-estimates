{# 品目ごとの人口で重み付けした平均が、公表の全国の値に近い (0 円を下回る値を 0 円にした分だけずれる)。
   すべての市区町村に同じ数の品目があり、10 大費目を足すと消費支出に近い。 #}
WITH average AS (
    SELECT t.item_code, SUM(t.annual_expenditure_yen * f.population) / SUM(f.population) AS estimated, ANY_VALUE(t.national_expenditure_yen) AS national
    FROM {{ ref('household_spending_expenditure_by_city_and_item') }} AS t
    INNER JOIN {{ ref('int_city_spending_features') }} AS f USING (city_code)
    GROUP BY t.item_code
),

city AS (
    SELECT
        city_code,
        COUNT(*) AS items,
        SUM(annual_expenditure_yen) FILTER (WHERE item_code = '001100000') AS total,
        SUM(annual_expenditure_yen) FILTER (WHERE item_level = 1 AND item_code BETWEEN '010000000' AND '100000000') AS major_items
    FROM {{ ref('household_spending_expenditure_by_city_and_item') }}
    GROUP BY city_code
)

SELECT item_code AS key FROM average WHERE ABS(estimated - national) > GREATEST(2, national * 0.05)
UNION ALL
SELECT city_code FROM city
WHERE items <> (SELECT COUNT(*) FROM {{ ref('stg_item_spending') }} WHERE survey_city_code = '00000') OR ABS(total - major_items) > 10
