{# 市区町村 × 品目の、1 世帯当たり年間の支出金額 (二人以上の世帯)。

   1. 家計調査の 52 都市の「全国平均との差」に、都市ごとの重み (int_item_spending_weights) を掛けて足す
   2. 人口で重み付けした全国の平均が、公表の全国の値に一致するように、品目ごとに同じ金額を足し引きする。0 円を下回る値は 0 円にする #}
WITH national AS (
    SELECT * FROM {{ ref('stg_item_spending') }} WHERE survey_city_code = '00000'
),

difference AS (
    SELECT w.city_code, s.item_code, SUM(w.weight * (s.expenditure - n.expenditure)) AS difference
    FROM {{ ref('int_item_spending_weights') }} AS w
    INNER JOIN {{ ref('stg_item_spending') }} AS s USING (survey_city_code)
    INNER JOIN national AS n USING (item_code)
    GROUP BY ALL
),

centered AS (
    SELECT
        d.city_code,
        d.item_code,
        d.difference - SUM(d.difference * f.population) OVER w / SUM(f.population) OVER w AS difference
    FROM difference AS d
    INNER JOIN {{ ref('int_city_spending_features') }} AS f USING (city_code)
    WINDOW w AS (PARTITION BY d.item_code)
)

SELECT
    c.city_code,
    m.prefecture,
    m.qualified_name AS city_and_county,
    n.item_code,
    n.item_name,
    n.item_level,
    n.item_parent AS parent_item_code,
    ROUND(GREATEST(n.expenditure + c.difference, 0))::BIGINT AS annual_expenditure_yen,
    ROUND(n.expenditure)::BIGINT AS national_expenditure_yen
FROM centered AS c
INNER JOIN national AS n USING (item_code)
LEFT JOIN e_stat.code.municipality_names AS m ON m.area_code = c.city_code AND m.valid_to IS NULL
ORDER BY c.city_code, n.item_code
