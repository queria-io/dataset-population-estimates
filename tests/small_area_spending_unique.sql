{# household_spending.small_area_spending は町丁・字等 × 費目で1行。 #}
SELECT key_code, item_code, COUNT(*) AS n
FROM {{ ref('small_area_spending') }}
GROUP BY ALL
HAVING COUNT(*) > 1
