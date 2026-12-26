{# 家計調査の品目分類の、二人以上の世帯の 1 世帯当たり年間の支出金額。全国 (survey_city_code = '00000') と、県庁所在市・政令指定都市
   (東京都は特別区全体の 13100) の 52 都市。標本が小さいので 5 年の平均にする。5 年そろわない品目は除く。e_stat から読む。 #}
SELECT
    CASE WHEN area_code = '00000' THEN area_code ELSE SUBSTR(area_name, 1, 5) END AS survey_city_code,
    item_code,
    MAX_BY(item_name, year) AS item_name,
    MAX_BY(item_level, year) AS item_level,
    MAX_BY(item_parent, year) AS item_parent,
    AVG(value) AS expenditure
FROM e_stat.household.expenditure_by_item
WHERE frequency = '年次'
  AND cat02 = '03'
  AND unit = '円'
  AND household_type LIKE '二人以上の世帯（%'
  AND year BETWEEN {{ var('item_spending_first_year') }} AND {{ var('item_spending_first_year') + 4 }}
GROUP BY ALL
HAVING COUNT(value) = 5
