{# 町丁別の住民基本台帳がある地域 (東京都と12の政令指定都市、富山市・豊田市・吹田市・尼崎市・
   函館市・水戸市・宇都宮市・川越市・柏市・福井市・岐阜市・
   豊中市・久留米市・大津市・
   旭川市・青森市・越谷市・金沢市・甲府市・奈良市・
   鳥取市・松江市・倉敷市・福山市・下関市) で、どの年も人口の 95% 以上の
   町丁・字等を住基の町丁と照合できていること。
   旭川市・福山市・奈良市は、住基の最新の時点が1月1日の前後 183 日に入らない年がある。その年は最後に照合できた
   年の値を延ばす (town_registry_extended) ので、この3市だけ、推計の最後の年に照合できた町丁・字等が無ければ、
   その年は延ばした値も照合できたものとして数える。それより前の年は、ほかの地域と同じく town_registry だけを数える。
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
            WHEN city_code = '01204' THEN '旭川市'
            WHEN city_code = '02201' THEN '青森市'
            WHEN city_code = '11222' THEN '越谷市'
            WHEN city_code = '17201' THEN '金沢市'
            WHEN city_code = '19201' THEN '甲府市'
            WHEN city_code = '29201' THEN '奈良市'
            WHEN city_code = '31201' THEN '鳥取市'
            WHEN city_code = '32201' THEN '松江市'
            WHEN city_code = '33202' THEN '倉敷市'
            WHEN city_code = '34207' THEN '福山市'
            WHEN city_code = '35201' THEN '下関市'
        END AS area,
        year,
        estimation_method,
        population_exact
    FROM {{ ref('current_population_population_by_small_area') }}
),

last_matched AS (
    SELECT area, MAX(year) AS last_year
    FROM areas
    WHERE estimation_method = 'town_registry'
    GROUP BY area
),

final_year AS (
    SELECT MAX(year) AS year FROM areas
)

SELECT
    a.area,
    a.year,
    SUM(a.population_exact) FILTER (
        WHERE a.estimation_method = 'town_registry'
            OR (
                a.estimation_method = 'town_registry_extended'
                AND a.area IN ('旭川市', '福山市', '奈良市')
                AND a.year > l.last_year
                AND a.year = (SELECT year FROM final_year)
            )
    ) / SUM(a.population_exact) AS matched_share
FROM areas AS a
LEFT JOIN last_matched AS l ON l.area = a.area
WHERE a.area IS NOT NULL
GROUP BY a.area, a.year
HAVING matched_share IS NULL OR matched_share < 0.95
