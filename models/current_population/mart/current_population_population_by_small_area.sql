{# 町丁・字等別の各年1月1日の人口 (2021 年から住民基本台帳の最新の年まで)。

   0. 町丁の人口を、施設等の世帯 (寮・病院・社会施設など) の人と一般世帯の人に分ける (int_small_area_institution)。
      施設等の世帯の人は 2020 年の男女・階級のまま、どの年も同じ人数にする。施設の入居者は入れ替わるので年をとらない。
      1〜3 は一般世帯の人だけに当てる。
   1. 町丁の中の分布: 町丁 x 男女 x 5歳階級の人口を、int_small_area_cohort の 2020 年 (国勢調査、10月1日) と
      2025 年・2030 年 (同じ市区町村の同じ生まれ年の人と同じ率で進めた値) の間で、10月1日からの経過で線形に内分する。
   2. 市区町村の合計: 2020 年の町丁の一般世帯の人を市区町村 (政令指定都市は区) ごとに足し、住民基本台帳の
      その年と 2021 年1月1日の比を男女 x 階級ごとに掛ける。
        合計(市区町村, 年, 男女, 階級) = 2020年(市区町村, 男女, 階級) × 住基(市区町村, 年, 男女, 階級) ÷ 住基(市区町村, 2021, 男女, 階級)
      住基の 2021 年の階級が 0 人のときは、その年の住基の人に、市区町村全体の 2020 年 ÷ 住基 2021 年を掛ける。
   3. 1 の分布を 2 の合計に、市区町村 x 男女 x 階級ごとに同じ倍率で合わせる。分布がその階級で 0 人のときは、
      町丁のその年の人口の割合で配る。
   4. 住民基本台帳にその年か 2021 年の行が無い市区町村 (2024 年に区を再編した浜松市の区など) は、
      名前がその前に付く市 (政令指定都市) の率を使い、それも無ければ都道府県の率を使う。
   5. 町丁別の住民基本台帳がある地域 (東京都と札幌市・仙台市・さいたま市・千葉市・横浜市・川崎市・名古屋市・堺市・神戸市・広島市・北九州市・福岡市・富山市・豊田市・吹田市・尼崎市) は、町丁・字等の合計を町丁の住基の増減で置き換える。
      名前で照合できた町丁・字等は 2020 年の人口 × 住基の町丁の その年 ÷ 2021 年 (int_town_registry_change)、
      照合できなかった町丁・字等は 0〜4 の値のままにし、市区町村ごとに 0〜4 の合計と同じになるよう同じ倍率で合わせる。
      男女・年齢の割合は 0〜4 のまま。施設等の世帯の人も町丁・字等と同じ倍率で動く。どちらで決めたかを estimation_method に入れる。

   値は国勢調査の水準で、住民基本台帳の人数ではない (住基の増減の割合だけを使う)。 #}
WITH area AS (
    SELECT
        key_code,
        ANY_VALUE(city_code) AS city_code,
        ANY_VALUE(prefecture) AS prefecture,
        ANY_VALUE(city_and_county) AS city_and_county,
        ANY_VALUE(area_name) AS area_name,
        SUM(population) AS population_2020
    FROM {{ ref('stg_small_area') }}
    GROUP BY key_code
),

institution AS (
    SELECT * FROM {{ ref('int_small_area_institution') }}
),

-- 一般世帯の人。施設等の世帯の人の割合を町丁の全階級から同じだけ除く
cohort AS (
    SELECT c.key_code, c.city_code, c.year, c.sex_code, c.band, c.population * (1 - i.institution_share) AS population
    FROM {{ ref('int_small_area_cohort') }} AS c
    INNER JOIN institution AS i ON i.key_code = c.key_code
),

-- 施設等の世帯の人。2020 年の男女・階級のまま、どの年も同じ人数
fixed AS (
    SELECT c.key_code, c.sex_code, c.band, c.population * i.institution_share AS population
    FROM {{ ref('int_small_area_cohort') }} AS c
    INNER JOIN institution AS i ON i.key_code = c.key_code
    WHERE c.year = 2020
),

registry AS (
    SELECT * FROM {{ ref('stg_registry_population_by_age') }}
),

years AS (
    SELECT DISTINCT
        year,
        reference_date,
        -- 内分する2つの国勢調査の年 (10月1日) と、下の年からの経過の割合
        2020 + 5 * CAST(FLOOR((year - 2020.75) / 5) AS INTEGER) AS lower_year,
        (year - 0.75 - (2020 + 5 * CAST(FLOOR((year - 2020.75) / 5) AS INTEGER))) / 5 AS weight
    FROM registry
),

-- 1. 町丁の中の分布
distribution AS (
    SELECT
        lo.key_code, lo.city_code, y.year, lo.sex_code, lo.band,
        lo.population * (1 - y.weight) + hi.population * y.weight AS population
    FROM years AS y
    INNER JOIN cohort AS lo ON lo.year = y.lower_year
    INNER JOIN cohort AS hi ON hi.year = y.lower_year + 5
        AND hi.key_code = lo.key_code AND hi.sex_code = lo.sex_code AND hi.band = lo.band
),

-- 2020 年の市区町村の一般世帯の人の合計
base AS (
    SELECT city_code, sex_code, band, SUM(population) AS population
    FROM cohort
    WHERE year = 2020
    GROUP BY ALL
),

-- 住基のその年と 2021 年。市区町村全体の 2020 年 ÷ 住基 2021 年 (level) も持つ
registry_change AS (
    SELECT
        r.city_code, r.year, r.sex_code, r.band, r.population, f.population AS population_2021,
        SUM(f.population) OVER (PARTITION BY r.city_code, r.year) AS city_population_2021
    FROM registry AS r
    INNER JOIN registry AS f ON f.year = 2021
        AND f.city_code = r.city_code AND f.sex_code = r.sex_code AND f.band = r.band
),

-- 4. 政令指定都市の区は、名前がその前に付く市を親にする (浜松市中区 -> 浜松市)
parent AS (
    SELECT
        c.city_code,
        arg_max(r.city_code, LENGTH(r.city_and_county)) AS parent_code
    FROM (SELECT DISTINCT city_code, prefecture, city_and_county FROM area) AS c
    INNER JOIN registry AS r
        ON r.area_level = 'municipality'
        AND r.prefecture = c.prefecture
        AND r.city_and_county LIKE '%市'
        AND c.city_and_county LIKE r.city_and_county || '_%'
    GROUP BY c.city_code
),

-- 年ごとに、自分の住基の行、親の市、都道府県の順に使える率を探す
city_year_source AS (
    SELECT
        c.city_code,
        y.year,
        CASE
            WHEN EXISTS (SELECT 1 FROM registry_change AS r WHERE r.city_code = c.city_code AND r.year = y.year)
                THEN c.city_code
            WHEN EXISTS (SELECT 1 FROM registry_change AS r WHERE r.city_code = p.parent_code AND r.year = y.year)
                THEN p.parent_code
            ELSE LEFT(c.city_code, 2) || '000'
        END AS source_code
    FROM (SELECT DISTINCT city_code FROM area) AS c
    CROSS JOIN years AS y
    LEFT JOIN parent AS p ON p.city_code = c.city_code
),

level AS (
    SELECT city_code, SUM(population) AS population FROM base GROUP BY ALL
),

-- 2. 市区町村の合計
target AS (
    SELECT
        b.city_code, s.year, b.sex_code, b.band,
        CASE
            WHEN r.population_2021 > 0 THEN b.population * r.population / r.population_2021
            -- 住基の 2021 年がその階級で 0 人のとき
            ELSE r.population * l.population / NULLIF(r.city_population_2021, 0)
        END AS population
    FROM base AS b
    INNER JOIN city_year_source AS s ON s.city_code = b.city_code
    INNER JOIN level AS l ON l.city_code = b.city_code
    INNER JOIN registry_change AS r ON r.city_code = s.source_code AND r.year = s.year
        AND r.sex_code = b.sex_code AND r.band = b.band
),

-- 3. 分布を合計に合わせる
estimated AS (
    SELECT
        d.key_code, d.year, d.band,
        t.population * COALESCE(
            d.population / NULLIF(SUM(d.population) OVER (PARTITION BY d.city_code, d.year, d.sex_code, d.band), 0),
            SUM(d.population) OVER (PARTITION BY d.key_code, d.year)
                / NULLIF(SUM(d.population) OVER (PARTITION BY d.city_code, d.year), 0),
            0
        ) AS population
    FROM distribution AS d
    INNER JOIN target AS t ON t.city_code = d.city_code AND t.year = d.year
        AND t.sex_code = d.sex_code AND t.band = d.band
    UNION ALL
    SELECT f.key_code, y.year, f.band, f.population
    FROM fixed AS f
    CROSS JOIN years AS y
),

-- 5. 町丁別の住基がある地域は、町丁・字等の合計を住基の増減で置き換える
cohort_total AS (
    SELECT e.key_code, a.city_code, e.year, SUM(e.population) AS population
    FROM estimated AS e
    INNER JOIN area AS a ON a.key_code = e.key_code
    GROUP BY ALL
),

town_raw AS (
    SELECT
        c.key_code, c.city_code, c.year, c.population AS cohort_population,
        CASE WHEN t.change IS NULL THEN 'cohort' ELSE 'town_registry' END AS estimation_method,
        CASE WHEN t.change IS NULL THEN c.population ELSE a.population_2020 * t.change END AS population
    FROM cohort_total AS c
    INNER JOIN area AS a ON a.key_code = c.key_code
    LEFT JOIN {{ ref('int_town_registry_change') }} AS t ON t.key_code = c.key_code AND t.year = c.year
),

town_total AS (
    SELECT
        *,
        population * SUM(cohort_population) OVER w / NULLIF(SUM(population) OVER w, 0) AS total
    FROM town_raw
    WINDOW w AS (PARTITION BY city_code, year)
),

adjusted AS (
    SELECT
        e.key_code, e.year, e.band, t.estimation_method,
        e.population * COALESCE(t.total / NULLIF(t.cohort_population, 0), 0) AS population
    FROM estimated AS e
    INNER JOIN town_total AS t ON t.key_code = e.key_code AND t.year = e.year
)

SELECT
    a.key_code,
    a.city_code,
    a.prefecture,
    a.city_and_county,
    a.area_name,
    e.year,
    y.reference_date,
    ANY_VALUE(e.estimation_method) AS estimation_method,
    ROUND(SUM(e.population), 1) AS population,
    SUM(e.population) AS population_exact,
    ROUND(SUM(e.population) FILTER (WHERE e.band < 3), 1) AS population_under_15,
    ROUND(SUM(e.population) FILTER (WHERE e.band BETWEEN 3 AND 12), 1) AS population_15_64,
    ROUND(SUM(e.population) FILTER (WHERE e.band >= 13), 1) AS population_65_over,
    ROUND(SUM(e.population) FILTER (WHERE e.band = 15), 1) AS population_75_over,
    a.population_2020
FROM adjusted AS e
INNER JOIN area AS a ON e.key_code = a.key_code
INNER JOIN years AS y ON y.year = e.year
GROUP BY a.key_code, a.city_code, a.prefecture, a.city_and_county, a.area_name, a.population_2020, e.year, y.reference_date
ORDER BY a.key_code, e.year
