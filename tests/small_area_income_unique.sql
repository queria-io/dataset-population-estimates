{# household_income.small_area_income は町丁・字等 × 年収階級で1行。 #}
SELECT key_code, income_class_code, COUNT(*) AS n
FROM {{ ref('small_area_income') }}
GROUP BY ALL
HAVING COUNT(*) > 1
