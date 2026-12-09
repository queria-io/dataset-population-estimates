{# household_spending.expenditure_by_small_area は町丁・字等 × 費目で1行。 #}
SELECT key_code, item_code, COUNT(*) AS n
FROM {{ ref('household_spending_expenditure_by_small_area') }}
GROUP BY ALL
HAVING COUNT(*) > 1
