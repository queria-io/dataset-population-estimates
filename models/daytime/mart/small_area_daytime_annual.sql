{# 町丁・字等別の各年1月1日の昼間人口 (丸める前)。日中も残る人 (staying) と、働く・学ぶために集まる人 (gathering) に分けて持つ。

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
        COALESCE(b.staying * COALESCE(n.population_exact / NULLIF(n.population_2020, 0), 1), 0) AS staying,
        COALESCE(b.gathering * c.workplace_growth, 0) AS gathering
    FROM {{ ref('current_population_population_by_small_area') }} AS n
    LEFT JOIN base AS b ON b.key_code = n.key_code
    LEFT JOIN {{ ref('municipal_daytime_annual') }} AS c ON c.city_code = n.city_code AND c.year = n.year
),

fitted AS (
    SELECT *, city_daytime / NULLIF(SUM(staying + gathering) OVER (PARTITION BY city_code, year), 0) AS scale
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
    population_exact AS nighttime_population,
    COALESCE(staying * scale, population_exact) AS staying,
    COALESCE(gathering * scale, 0) AS gathering
FROM fitted
