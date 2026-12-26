{# household_savings.households_by_small_area が町丁・字等 × 貯蓄 3 区分で 1 行で、3 区分を足すと一般世帯数に、
   町丁・字等を足すと市区町村別の表に一致すること。結果が 0 行ならテスト成功。
   反復比例調整は町丁・字等の合計に最後に合わせるので、市区町村別の値とはわずかにずれる。許容は 1 世帯 (実測は 0.01 世帯未満)。 #}
WITH small_area AS (
    SELECT * FROM {{ ref('household_savings_households_by_small_area') }}
)

SELECT 'small_area' AS check_name, area_code AS key, SUM(households_exact) AS value, ANY_VALUE(general_households) AS expected
FROM small_area
GROUP BY area_code
HAVING COUNT(*) <> 3
    OR COUNT(DISTINCT savings_class_code) <> 3
    OR MIN(households_exact) < 0
    OR COALESCE(ABS(SUM(households_exact) - ANY_VALUE(general_households)), 1e9) > 0.01

UNION ALL

SELECT 'city', c.city_code || '/' || c.savings_class_code, s.households, c.households_exact
FROM {{ ref('household_savings_households_by_city') }} AS c
LEFT JOIN (
    SELECT city_code, savings_class_code, SUM(households_exact) AS households
    FROM small_area
    GROUP BY ALL
) AS s USING (city_code, savings_class_code)
WHERE COALESCE(ABS(s.households - c.households_exact), 1e9) > 1
