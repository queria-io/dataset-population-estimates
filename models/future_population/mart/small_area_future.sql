{# 町丁・字等別の将来推計人口。

   町丁・字等の 2020 年の人口 (国勢調査、境界データの人口) に、市区町村の将来推計人口の 2020 年に対する比を掛ける。
     人口(町丁, 年) = 人口(町丁, 2020) × 推計人口(市区町村, 年) ÷ 推計人口(市区町村, 2020)
   同じ市区町村の町丁は、すべて同じ率で増減する。
   人数ではなく比を使うのは、将来推計人口の市区町村の値が 1km メッシュを集計したもので
   (市区町村をまたぐメッシュは均等に分けている)、2020 年でも国勢調査の市区町村の人口と少しずれるため。

   国勢調査で秘匿の町丁・字等は人口 0 で、合算先の町丁・字等に入っているので、将来も 0 になる。
   福島県の浜通りの13市町村は、元の将来推計人口が 1 つにまとめて (07999) 推計しているので、
   その比を使う。市区町村の行が無いときは、都道府県コード + 999 の行を探す。 #}
WITH area AS (
    SELECT
        key_code,
        ANY_VALUE(city_code) AS city_code,
        ANY_VALUE(prefecture_name) AS prefecture_name,
        ANY_VALUE(city_name) AS city_name,
        ANY_VALUE(area_name) AS area_name,
        SUM(jinko) AS population_2020
    FROM {{ ref('raw_small_area') }}
    GROUP BY key_code
),

ratios AS (
    SELECT f.city_code, f.year, f.population / NULLIF(b.population, 0) AS ratio
    FROM {{ ref('raw_future_population') }} AS f
    INNER JOIN {{ ref('raw_future_population') }} AS b ON f.city_code = b.city_code AND b.year = 2020
    WHERE f.year > 2020
)

SELECT
    a.key_code,
    a.city_code,
    a.prefecture_name,
    a.city_name,
    a.area_name,
    r.year,
    ROUND(a.population_2020 * r.ratio, 1) AS population,
    a.population_2020 * r.ratio AS population_exact,
    a.population_2020,
    ROUND(r.ratio, 4) AS ratio_to_2020
FROM area AS a
INNER JOIN ratios AS r
    ON r.city_code = CASE
        WHEN a.city_code IN (SELECT city_code FROM ratios) THEN a.city_code
        ELSE LEFT(a.city_code, 2) || '999'
    END
ORDER BY a.key_code, r.year
