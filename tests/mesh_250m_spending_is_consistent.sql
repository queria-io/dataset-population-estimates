{# household_spending.expenditure_by_mesh_250m は 250m メッシュ × 費目で 1 行。全国の費目別の支出は町丁・字等別の合計と一致する。 #}
SELECT 'unique' AS check_name, CONCAT_WS(' ', mesh_code, item_code) AS detail
FROM {{ ref('household_spending_expenditure_by_mesh_250m') }}
GROUP BY mesh_code, item_code
HAVING COUNT(*) > 1
UNION ALL
SELECT 'total', CONCAT_WS(' ', item_code, m.yen, t.yen)
FROM (SELECT item_code, SUM(monthly_expenditure_yen) AS yen FROM {{ ref('household_spending_expenditure_by_small_area') }} GROUP BY ALL) AS t
LEFT JOIN (SELECT item_code, SUM(monthly_expenditure_yen) AS yen FROM {{ ref('household_spending_expenditure_by_mesh_250m') }} GROUP BY ALL) AS m USING (item_code)
WHERE m.yen IS NULL OR ABS(m.yen / t.yen - 1) > 0.001
