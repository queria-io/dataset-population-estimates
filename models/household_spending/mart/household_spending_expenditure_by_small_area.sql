{# 町丁・字等別の1か月間の消費支出 (推計)。

   町丁・字等の年収階級別の世帯数 (household_income.households_by_small_area) に、全国の年収階級別の
   1世帯当たりの消費支出を掛けて足す。
     支出(町丁, 費目) = Σ_年収階級 世帯数(町丁, 年収) × 1世帯当たり支出(年収, 費目)
   年収が同じなら、地域によらず支出は同じだと仮定する。物価や地域の暮らし方の差は入らない。

   世帯数は国勢調査 (2020年)、年収の分布は住宅・土地統計調査 (2023年)、支出は全国家計構造調査
   (2019年) で、3つの年をまたいで組み合わせている。 #}
SELECT
    i.key_code,
    ANY_VALUE(i.city_code) AS city_code,
    ANY_VALUE(i.prefecture) AS prefecture,
    ANY_VALUE(i.city_and_county) AS city_and_county,
    ANY_VALUE(i.area_name) AS area_name,
    s.item_code,
    ANY_VALUE(s.item_name) AS item_name,
    ROUND(SUM(i.households_exact * s.expenditure)) AS monthly_expenditure_yen,
    ROUND(SUM(i.households_exact * s.expenditure) / NULLIF(ANY_VALUE(i.general_households), 0)) AS expenditure_per_household_yen,
    ANY_VALUE(i.general_households) AS general_households,
    ANY_VALUE(i.is_secret) AS is_secret
FROM {{ ref('household_income_households_by_small_area') }} AS i
INNER JOIN {{ ref('spending_by_income_class') }} AS s ON i.income_class_code = s.income_class_code
GROUP BY i.key_code, s.item_code
ORDER BY i.key_code, s.item_code
