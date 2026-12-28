{# 毎年の昼間人口は 市区町村 × 年、町丁・字等 × 年 で 1 行。全国の流出と流入の合計は等しく、
   町丁・字等の合計は市区町村の値に一致し、2021 年の値は 2020 年の国勢調査の値と 10% 以内の差に収まる。 #}
WITH town AS (
    SELECT city_code, year, SUM(daytime_population) AS population, COUNT(*) AS areas
    FROM {{ ref('daytime_population_by_small_area_annual') }}
    GROUP BY ALL
)

SELECT 'unique city' AS check_name, CONCAT_WS(' ', city_code, year) AS detail
FROM {{ ref('daytime_population_by_city_annual') }}
GROUP BY city_code, year
HAVING COUNT(*) > 1
UNION ALL
SELECT 'unique town', CONCAT_WS(' ', key_code, year)
FROM {{ ref('daytime_population_by_small_area_annual') }}
GROUP BY key_code, year
HAVING COUNT(*) > 1
UNION ALL
-- 小数第1位に丸めた分の差
SELECT 'town total', CONCAT_WS(' ', c.city_code, c.year, c.daytime_population, t.population)
FROM {{ ref('daytime_population_by_city_annual') }} AS c
LEFT JOIN town AS t USING (city_code, year)
WHERE ABS(COALESCE(t.population, 0) - c.daytime_population) > 1 + 0.05 * COALESCE(t.areas, 0)
UNION ALL
SELECT 'flow balance', CONCAT_WS(' ', year, SUM(outflow), SUM(inflow))
FROM {{ ref('daytime_population_by_city_annual') }}
GROUP BY year
HAVING ABS(SUM(outflow) / SUM(inflow) - 1) > 0.001
UNION ALL
SELECT 'near census', CONCAT_WS(' ', city_code, daytime_population, daytime_population_2020)
FROM {{ ref('daytime_population_by_city_annual') }}
WHERE year = 2021 AND daytime_population_2020 >= 1000 AND ABS(daytime_population / daytime_population_2020 - 1) > 0.1
UNION ALL
SELECT 'negative', city_code FROM {{ ref('daytime_population_by_city_annual') }} WHERE daytime_population < 0
