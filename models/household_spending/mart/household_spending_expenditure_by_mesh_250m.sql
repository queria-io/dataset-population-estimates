{# 250m メッシュ別の1か月間の消費支出 (推計)。メッシュの年収階級別の世帯数 (household_income.households_by_mesh_250m) に、
   町丁・字等別の推計と同じ全国の年収階級別の1世帯当たりの消費支出を掛けて足す。 #}
SELECT
    i.mesh_code,
    i.mesh_80km_code,
    s.item_code,
    ANY_VALUE(s.item_name) AS item_name,
    ROUND(SUM(i.households * s.expenditure)) AS monthly_expenditure_yen,
    ROUND(SUM(i.households * s.expenditure) / SUM(i.households)) AS expenditure_per_household_yen,
    ANY_VALUE(i.general_households) AS general_households
FROM {{ ref('household_income_households_by_mesh_250m') }} AS i
INNER JOIN {{ ref('spending_by_income_class') }} AS s USING (income_class_code)
GROUP BY i.mesh_code, i.mesh_80km_code, s.item_code
ORDER BY i.mesh_code, s.item_code
