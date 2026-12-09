{# household_income.households_by_small_area は町丁・字等 × 年収階級で1行。 #}
SELECT key_code, income_class_code, COUNT(*) AS n
FROM {{ ref('household_income_households_by_small_area') }}
GROUP BY ALL
HAVING COUNT(*) > 1
