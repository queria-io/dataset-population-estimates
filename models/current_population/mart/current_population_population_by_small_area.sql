{# 町丁・字等別の各年1月1日の人口 (2021 年から住民基本台帳の最新の年まで)。

   1. 2020 年の国勢調査を起点に、住民基本台帳の増減で各年まで進める (int_small_area_current_from_2020)。
   2. 2025 年の国勢調査を起点に、1 の増減だけを使って各年まで戻す (または進める)。
        人口(町丁, 年) = 2025年(町丁) + (1(町丁, 年) − 1(町丁, 2025年10月1日)) × 2025年(町丁) ÷ 1(町丁, 2025年10月1日)
      1 の人口が 2025 年10月1日より多い年は、2025年(町丁) ÷ 1(町丁, 2025年10月1日) の上限を 1 にする
      (int_small_area_current_from_2020 の 5 と同じ)。
   3. 2 つの国勢調査の間の年は、1 と 2 を日数で加重平均する。2020 年10月1日に近い年ほど 1 を、2025 年10月1日に近い年ほど
      2 を重く見る。2025 年10月1日より後の年は 2 を使う。
   4. 市区町村の合計にも 1〜3 を当て、町丁・字等の値を、市区町村ごとに同じ倍率でこの合計に合わせる。
   5. 年齢の階級ごとにも 1〜3 を当て、その割合で 4 の町丁・字等の人口を分ける。

   値は国勢調査の水準で、住民基本台帳の人数ではない (住基の増減だけを使う)。 #}
WITH area AS (
    SELECT
        key_code,
        ANY_VALUE(city_code) AS city_code,
        ANY_VALUE(prefecture) AS prefecture,
        ANY_VALUE(city_and_county) AS city_and_county,
        ANY_VALUE(area_name) AS area_name,
        SUM(population)::BIGINT AS population_2020
    FROM {{ ref('stg_small_area') }}
    GROUP BY key_code
),

-- weight: 2025 年の国勢調査から戻した値の重み
years AS (
    SELECT DISTINCT
        year, reference_date,
        LEAST(DATE_DIFF('day', DATE '2020-10-01', reference_date) / DATE_DIFF('day', DATE '2020-10-01', DATE '2025-10-01'), 1) AS weight
    FROM {{ ref('stg_registry_population_by_age') }}
),

band AS (
    SELECT
        e.key_code, e.city_code, e.year, e.band, e.estimation_method, y.weight,
        e.population AS estimate, c.expected, c.population AS census
    FROM {{ ref('int_small_area_current_from_2020') }} AS e
    INNER JOIN {{ ref('int_small_area_census_2025') }} AS c ON c.key_code = e.key_code AND c.band = e.band
    INNER JOIN years AS y ON y.year = e.year
),

town_sum AS (
    SELECT
        key_code, city_code, year, ANY_VALUE(estimation_method) AS estimation_method, ANY_VALUE(weight) AS weight,
        SUM(estimate) AS estimate, SUM(expected) AS expected, SUM(census) AS census
    FROM band
    GROUP BY key_code, city_code, year
),

city_sum AS (
    SELECT
        city_code, year, ANY_VALUE(weight) AS weight,
        SUM(estimate) AS estimate, SUM(expected) AS expected, SUM(census) AS census
    FROM town_sum
    GROUP BY city_code, year
),

city_total AS (
    SELECT city_code, year, (1 - weight) * estimate + weight * {{ carried_population('census', 'expected', 'estimate') }} AS population
    FROM city_sum
),

town_raw AS (
    SELECT
        key_code, city_code, year, estimation_method, census,
        (1 - weight) * estimate + weight * {{ carried_population('census', 'expected', 'estimate') }} AS population
    FROM town_sum
),

town_total AS (
    SELECT
        t.key_code, t.year, t.estimation_method, t.census,
        COALESCE(t.population * c.population / NULLIF(SUM(t.population) OVER (PARTITION BY t.city_code, t.year), 0), 0) AS population
    FROM town_raw AS t
    INNER JOIN city_total AS c ON c.city_code = t.city_code AND c.year = t.year
),

band_raw AS (
    SELECT
        key_code, year, band,
        (1 - weight) * estimate + weight * {{ carried_population('census', 'expected', 'estimate') }} AS population
    FROM band
),

adjusted AS (
    SELECT
        b.key_code, b.year, b.band, t.estimation_method, t.census,
        COALESCE(t.population * b.population / NULLIF(SUM(b.population) OVER (PARTITION BY b.key_code, b.year), 0), 0) AS population
    FROM band_raw AS b
    INNER JOIN town_total AS t ON t.key_code = b.key_code AND t.year = b.year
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
    a.population_2020,
    ROUND(ANY_VALUE(e.census), 1) AS population_2025
FROM adjusted AS e
INNER JOIN area AS a ON e.key_code = a.key_code
INNER JOIN years AS y ON y.year = e.year
GROUP BY a.key_code, a.city_code, a.prefecture, a.city_and_county, a.area_name, a.population_2020, e.year, y.reference_date
ORDER BY a.key_code, e.year
