{# すべての市区町村に、調査の年 1 つと、その 1〜3 年先の推計がある。 #}
SELECT city_code
FROM {{ ref('students_junior_high_students_by_city_annual') }}
GROUP BY city_code
HAVING COUNT(*) <> 4
    OR COUNT(DISTINCT year) <> 4
    OR COUNT(*) FILTER (is_forecast) <> 3
    OR MIN(year) <> MIN(year) FILTER (NOT is_forecast)
