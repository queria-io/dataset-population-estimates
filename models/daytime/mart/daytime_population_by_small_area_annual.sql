{# 町丁・字等別の各年1月1日の昼間人口。

   2020 年の昼間人口を、そこに住んで日中も残る人と、働く・学ぶために集まる人に分け、
   前者は町丁・字等の夜間人口の増減、後者は市区町村の中で働く・学ぶ人の増減 (workplace_growth) で進める。
   最後に、市区町村ごとに同じ倍率で municipal_daytime_annual の昼間人口に合わせる。
   国勢調査の昼間人口が無い市区町村は夜間人口のまま。 #}
WITH base AS (
    SELECT key_code, SUM(staying) AS staying, SUM(population - staying) AS gathering
    FROM {{ ref('int_small_area_daytime_age') }}
    GROUP BY key_code
),

moved AS (
    SELECT
        n.*,
        c.daytime_population AS city_daytime,
        COALESCE(b.staying * COALESCE(n.population_exact / NULLIF(n.population_2020, 0), 1), 0)
        + COALESCE(b.gathering * c.workplace_growth, 0) AS estimate
    FROM {{ ref('current_population_population_by_small_area') }} AS n
    LEFT JOIN base AS b ON b.key_code = n.key_code
    LEFT JOIN {{ ref('municipal_daytime_annual') }} AS c ON c.city_code = n.city_code AND c.year = n.year
),

fitted AS (
    SELECT *, COALESCE(city_daytime * estimate / NULLIF(SUM(estimate) OVER (PARTITION BY city_code, year), 0), population_exact) AS daytime_population
    FROM moved
)

SELECT
    key_code,
    city_code,
    prefecture,
    city_and_county,
    area_name,
    year,
    reference_date,
    ROUND(population_exact, 1) AS nighttime_population,
    ROUND(daytime_population, 1) AS daytime_population
FROM fitted
ORDER BY key_code, year
