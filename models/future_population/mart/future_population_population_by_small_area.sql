{# 町丁・字等別の将来推計人口。

   町丁・字等の 2020 年の男女・5歳階級別の人口を、市区町村の同じ生まれ年の人と同じ率で 5 年ずつ進める
   (コーホートの比)。市区町村の率は社人研の地域別将来推計人口 (令和5年推計) から取る。
     人口(町丁, 年, 階級 a) = 人口(町丁, 2020, 階級 a - k) × 推計(市区町村, 年, a) ÷ 推計(市区町村, 2020, a - k)
   k は 2020 年からの 5 年の数。75 歳以上は開いた階級なので、そこへ入る階級をまとめて進める。
   2020 年より後に生まれた人 (階級 a < k) は、市区町村の推計を町丁の 20〜39 歳の女性の人口に比例して配る。
   2020 年に市区町村でその世代が 0 人のとき (小さな村で転入を見込む世代など) は、町丁の人口の割合で配る。
   高齢者の多い町丁は早く減り、子育て世代の多い町丁は子どもが増える。

   町丁の 2020 年の人口は境界データの人口で、国勢調査の男女・年齢の割合で分ける。そのうえで、市区町村の合計が
   推計の 2020 年の男女・年齢別の人口に合うように、市区町村の中で男女・年齢ごとに同じ倍率を掛ける
   (推計は年齢「不詳」を年齢ごとに割り振っており、その分を町丁にも同じ形で配る)。
   年齢の内訳が無い町丁・字等は、市区町村の 2020 年の推計の割合を使う。
   国勢調査で秘匿の町丁・字等は人口 0 で、合算先の町丁・字等に入っているので、将来も 0 になる。
   福島県の浜通りの13市町村は、元の推計が 1 つにまとめて (07999) あるので、その率を使う。
   市区町村の行が無いときは、都道府県コード + 999 の行を探す。 #}
WITH area AS (
    SELECT
        key_code,
        ANY_VALUE(city_code) AS area_city_code,
        ANY_VALUE(prefecture) AS prefecture,
        ANY_VALUE(city_and_county) AS city_and_county,
        ANY_VALUE(area_name) AS area_name,
        SUM(population) AS population_2020
    FROM {{ ref('stg_small_area') }}
    GROUP BY key_code
),

projected AS (
    SELECT * FROM {{ ref('stg_future_population') }}
),

area_city AS (
    SELECT
        a.*,
        CASE
            WHEN a.area_city_code IN (SELECT city_code FROM projected) THEN a.area_city_code
            ELSE LEFT(a.area_city_code, 2) || '999'
        END AS city_code
    FROM area AS a
),

area_share AS (
    SELECT *, population_2020 / NULLIF(SUM(population_2020) OVER (PARTITION BY city_code), 0) AS population_share
    FROM area_city
),

-- 町丁の 2020 年の男女・階級の割合。内訳が無ければ市区町村の割合
census AS (
    SELECT key_code, sex_code, band, population / NULLIF(SUM(population) OVER (PARTITION BY key_code), 0) AS share
    FROM {{ ref('stg_small_area_age') }}
),

structure AS (
    SELECT a.key_code, a.city_code, s.sex_code, s.band, a.population_2020 * s.share AS population
    FROM area_city AS a
    INNER JOIN census AS s ON a.key_code = s.key_code
    WHERE s.share IS NOT NULL
    UNION ALL
    SELECT a.key_code, a.city_code, p.sex_code, p.band,
        a.population_2020 * p.population / SUM(p.population) OVER (PARTITION BY a.key_code)
    FROM area_city AS a
    INNER JOIN projected AS p ON a.city_code = p.city_code AND p.year = 2020
    WHERE a.key_code NOT IN (SELECT key_code FROM census WHERE share IS NOT NULL)
),

-- 市区町村の中で男女・階級ごとに同じ倍率を掛けて、合計を推計の 2020 年に合わせる。
-- 推計は年齢「不詳」を年齢ごとに割り振っているので、町丁の割合のままでは都心の区などで構成がずれる
fitted AS (
    SELECT st.key_code, st.city_code, st.sex_code, st.band,
        COALESCE(st.population * p.population / NULLIF(SUM(st.population) OVER (PARTITION BY st.city_code, st.sex_code, st.band), 0),
            st.population) AS population
    FROM structure AS st
    LEFT JOIN projected AS p ON p.city_code = st.city_code AND p.year = 2020
        AND p.sex_code = st.sex_code AND p.band = st.band
),

steps AS (
    SELECT DISTINCT year, (year - 2020) // 5 AS k FROM projected WHERE year > 2020
),

-- 年 (k) の階級 band に、2020 年のどの階級 (source) が進むか
cohorts AS (
    SELECT s.year, s.k, b.band, src.band AS source
    FROM steps AS s
    CROSS JOIN range(16) AS b(band)
    CROSS JOIN range(16) AS src(band)
    WHERE b.band >= s.k
      AND (src.band = b.band - s.k OR (b.band = 15 AND src.band >= 15 - s.k))
),

survived AS (
    SELECT st.key_code, st.city_code, c.year, st.sex_code, c.band, SUM(st.population) AS population
    FROM fitted AS st
    INNER JOIN cohorts AS c ON st.band = c.source
    GROUP BY ALL
),

-- 市区町村の推計を、その世代の 2020 年の人口の割合で町丁に配る。
-- 2020 年に市区町村でその世代が 0 人のとき (小さな村で転入を見込む世代) は、町丁の人口の割合で配る
aged AS (
    SELECT v.key_code, v.year, v.band,
        p.population * COALESCE(
            v.population / NULLIF(SUM(v.population) OVER (PARTITION BY v.city_code, v.year, v.sex_code, v.band), 0),
            a.population_share
        ) AS population
    FROM survived AS v
    INNER JOIN area_share AS a ON v.key_code = a.key_code
    INNER JOIN projected AS p ON p.city_code = v.city_code AND p.year = v.year
        AND p.sex_code = v.sex_code AND p.band = v.band
),

-- 20〜39 歳 (band 4〜7) の女性
mothers AS (
    SELECT key_code, city_code, SUM(population) AS women
    FROM fitted
    WHERE sex_code = '2' AND band BETWEEN 4 AND 7
    GROUP BY ALL
),

born AS (
    SELECT m.key_code, s.year, p.band,
        p.population * COALESCE(
            m.women / NULLIF(SUM(m.women) OVER (PARTITION BY m.city_code, s.year, p.band, p.sex_code), 0),
            a.population_share
        ) AS population
    FROM mothers AS m
    INNER JOIN area_share AS a ON m.key_code = a.key_code
    INNER JOIN steps AS s ON TRUE
    INNER JOIN projected AS p ON p.city_code = m.city_code AND p.year = s.year AND p.band < s.k
),

estimated AS (
    SELECT key_code, year, band, population FROM aged
    UNION ALL
    SELECT key_code, year, band, population FROM born
)

SELECT
    a.key_code,
    a.area_city_code AS city_code,
    a.prefecture,
    a.city_and_county,
    a.area_name,
    e.year,
    ROUND(SUM(e.population), 1) AS population,
    SUM(e.population) AS population_exact,
    ROUND(SUM(e.population) FILTER (WHERE e.band < 3), 1) AS population_under_15,
    ROUND(SUM(e.population) FILTER (WHERE e.band BETWEEN 3 AND 12), 1) AS population_15_64,
    ROUND(SUM(e.population) FILTER (WHERE e.band >= 13), 1) AS population_65_over,
    ROUND(SUM(e.population) FILTER (WHERE e.band = 15), 1) AS population_75_over,
    a.population_2020
FROM estimated AS e
INNER JOIN area_city AS a ON e.key_code = a.key_code
GROUP BY a.key_code, a.area_city_code, a.prefecture, a.city_and_county, a.area_name, a.population_2020, e.year
ORDER BY a.key_code, e.year
