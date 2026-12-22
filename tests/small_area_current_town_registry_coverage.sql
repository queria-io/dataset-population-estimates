{# 町丁別の住民基本台帳がある地域 (東京都と6つの政令指定都市) で、どの年も人口の 95% 以上の
   町丁・字等を住基の町丁と照合できていること。
   名前の正規化 (int_town_registry_change) が壊れたり、住基の表の形が変わったりすると落ちる。 #}

WITH areas AS (
    SELECT
        CASE
            WHEN city_code LIKE '13%' THEN '東京都'
            WHEN city_code BETWEEN '01101' AND '01110' THEN '札幌市'
            WHEN city_code BETWEEN '14101' AND '14118' THEN '横浜市'
            WHEN city_code BETWEEN '14131' AND '14137' THEN '川崎市'
            WHEN city_code BETWEEN '23101' AND '23116' THEN '名古屋市'
            WHEN city_code BETWEEN '28101' AND '28111' THEN '神戸市'
            WHEN city_code BETWEEN '40131' AND '40137' THEN '福岡市'
        END AS area,
        year,
        estimation_method,
        population_exact
    FROM {{ ref('current_population_population_by_small_area') }}
)

SELECT
    area,
    year,
    SUM(population_exact) FILTER (WHERE estimation_method = 'town_registry') / SUM(population_exact) AS matched_share
FROM areas
WHERE area IS NOT NULL
GROUP BY area, year
HAVING matched_share IS NULL OR matched_share < 0.95
