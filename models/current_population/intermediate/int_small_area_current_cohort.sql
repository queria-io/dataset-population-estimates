{# 町丁・字等別・5歳階級別の各年1月1日の人口のうち、町丁別の住民基本台帳を使う前の値 (mart の 0〜4)。
   方法は current_population_population_by_small_area の説明の 0〜4 のとおり。mart はこの表に 5 を当てる。
   1 つのクエリで 0〜5 を続けて計算すると、町丁 x 男女 x 階級 x 年の中間の結果が一時ファイルに溢れて
   ディスクを使い切るので、ここで一度テーブルにする。mart は男女を出さないので、男女は足して持つ。 #}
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
)

SELECT key_code, year, band, SUM(population) AS population
FROM estimated
GROUP BY ALL
