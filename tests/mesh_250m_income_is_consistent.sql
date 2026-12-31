{# household_income.households_by_mesh_250m は 250m メッシュ × 年収階級で 1 行。
   メッシュに分けた世帯は町丁・字等 × 所有の関係ごとに元の世帯数と、全国の年収階級別の世帯数は町丁・字等別の合計と一致する。 #}
SELECT 'unique' AS check_name, CONCAT_WS(' ', mesh_code, income_class_code) AS detail
FROM {{ ref('household_income_households_by_mesh_250m') }}
GROUP BY mesh_code, income_class_code
HAVING COUNT(*) > 1
UNION ALL
SELECT 'tenure', CONCAT_WS(' ', key_code, tenure_group)
FROM {{ ref('int_small_area_tenure_households') }} AS t
LEFT JOIN (
    SELECT key_code, tenure_group, SUM(households) AS placed FROM {{ ref('int_small_area_mesh_tenure') }} GROUP BY ALL
) AS m USING (key_code, tenure_group)
WHERE ABS(t.households - COALESCE(m.placed, 0)) > 0.001
UNION ALL
SELECT 'total', CONCAT_WS(' ', income_class_code, m.households, t.households)
FROM (SELECT income_class_code, SUM(households_exact) AS households FROM {{ ref('household_income_households_by_small_area') }} GROUP BY ALL) AS t
LEFT JOIN (SELECT income_class_code, SUM(households) AS households FROM {{ ref('household_income_households_by_mesh_250m') }} GROUP BY ALL) AS m USING (income_class_code)
WHERE m.households IS NULL OR ABS(m.households / t.households - 1) > 0.001
