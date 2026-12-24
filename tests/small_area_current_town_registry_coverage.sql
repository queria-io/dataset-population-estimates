{# 町丁別の住民基本台帳がある地域 (東京都と12の政令指定都市、富山市・豊田市・吹田市・尼崎市・
   函館市・水戸市・宇都宮市・川越市・柏市・福井市・岐阜市・
   豊中市・久留米市・大津市) で、どの年も人口の 95% 以上の
   町丁・字等を住基の町丁と照合できていること。
   名前の正規化 (int_town_registry_change) が壊れたり、住基の表の形が変わったりすると落ちる。 #}

WITH areas AS (
    SELECT
        CASE
            WHEN city_code LIKE '13%' THEN '東京都'
            WHEN city_code BETWEEN '01101' AND '01110' THEN '札幌市'
            WHEN city_code BETWEEN '04101' AND '04105' THEN '仙台市'
            WHEN city_code BETWEEN '11101' AND '11110' THEN 'さいたま市'
            WHEN city_code BETWEEN '12101' AND '12106' THEN '千葉市'
            WHEN city_code BETWEEN '14101' AND '14118' THEN '横浜市'
            WHEN city_code BETWEEN '14131' AND '14137' THEN '川崎市'
            WHEN city_code BETWEEN '23101' AND '23116' THEN '名古屋市'
            WHEN city_code BETWEEN '27141' AND '27147' THEN '堺市'
            WHEN city_code BETWEEN '28101' AND '28111' THEN '神戸市'
            WHEN city_code BETWEEN '34101' AND '34108' THEN '広島市'
            WHEN city_code BETWEEN '40101' AND '40109' THEN '北九州市'
            WHEN city_code BETWEEN '40131' AND '40137' THEN '福岡市'
            WHEN city_code = '16201' THEN '富山市'
            WHEN city_code = '23211' THEN '豊田市'
            WHEN city_code = '27205' THEN '吹田市'
            WHEN city_code = '28202' THEN '尼崎市'
            WHEN city_code = '01202' THEN '函館市'
            WHEN city_code = '08201' THEN '水戸市'
            WHEN city_code = '09201' THEN '宇都宮市'
            WHEN city_code = '11201' THEN '川越市'
            WHEN city_code = '12217' THEN '柏市'
            WHEN city_code = '18201' THEN '福井市'
            WHEN city_code = '21201' THEN '岐阜市'
            WHEN city_code = '27203' THEN '豊中市'
            WHEN city_code = '40203' THEN '久留米市'
            WHEN city_code = '25201' THEN '大津市'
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
