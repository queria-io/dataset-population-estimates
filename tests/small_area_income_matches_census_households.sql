{# household_income.small_area_income の年収階級を足すと、町丁・字等の一般世帯数
   (国勢調査の住宅に住む一般世帯) に戻ること。分布の割合はどれも足して 1 なので、
   分布の選び方を取り違えて抜けや重なりが出ない限り、general_households の丸め (小数第1位) の範囲で一致する。 #}
SELECT key_code, ANY_VALUE(general_households) AS general_households, SUM(households_exact) AS estimated
FROM {{ ref('small_area_income') }}
GROUP BY key_code
HAVING ABS(SUM(households_exact) - ANY_VALUE(general_households)) > 0.051
