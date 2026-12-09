{# 10大費目を足すと消費支出 (2101) に戻ること。元の表で10大費目の和と消費支出は円未満の丸めで
   最大2円ずれ、各列を円に丸めているので、世帯あたり3円と丸めの 6 円までを許す。 #}
SELECT
    key_code,
    MAX(monthly_expenditure_yen) FILTER (WHERE item_code = '2101') AS total,
    SUM(monthly_expenditure_yen) FILTER (WHERE item_code <> '2101') AS items,
    ANY_VALUE(general_households) AS general_households
FROM {{ ref('household_spending_expenditure_by_small_area') }}
GROUP BY key_code
HAVING ABS(COALESCE(total, 0) - COALESCE(items, 0)) > 3 * COALESCE(ANY_VALUE(general_households), 0) + 6
