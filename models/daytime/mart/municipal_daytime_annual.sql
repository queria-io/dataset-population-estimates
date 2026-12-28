{# 市区町村別の各年1月1日の昼間人口 (丸める前)。

     流出(市区町村, 年) = 2020年の流出 × 夜間人口(年) ÷ 2020年の夜間人口
     流入(市区町村, 年) = 2020年の流入 × 流出の合計(年) ÷ 2020年の流出の合計
     昼間人口           = 夜間人口 − 流出 + 流入

   流入に掛ける倍率は、県内の行き来は都道府県ごと、県外との行き来は全国の流出の合計から求める。
   workplace_growth は、市区町村の中で働く・学ぶ人の 2020 年に対する倍率。 #}
WITH night AS (
    SELECT city_code, year, reference_date, SUM(population_exact) AS population
    FROM {{ ref('current_population_population_by_small_area') }}
    GROUP BY ALL
),

outflow AS (
    SELECT
        n.year,
        n.reference_date,
        n.population AS nighttime_population,
        c.* EXCLUDE (nighttime_population),
        COALESCE(n.population / NULLIF(c.nighttime_population, 0), 1) AS growth
    FROM night AS n
    INNER JOIN {{ ref('stg_city_commuting') }} AS c ON c.city_code = n.city_code
),

flow AS (
    SELECT
        *,
        (outflow_in_pref + outflow_other_pref) * growth AS outflow,
        inflow_in_pref * COALESCE(SUM(outflow_in_pref * growth) OVER pref / NULLIF(SUM(outflow_in_pref) OVER pref, 0), 1)
        + inflow_other_pref * SUM(outflow_other_pref * growth) OVER nation / SUM(outflow_other_pref) OVER nation AS inflow
    FROM outflow
    WINDOW pref AS (PARTITION BY year, prefecture_code), nation AS (PARTITION BY year)
)

SELECT
    city_code,
    year,
    reference_date,
    nighttime_population,
    outflow,
    inflow,
    nighttime_population - outflow + inflow AS daytime_population,
    daytime_population AS daytime_population_2020,
    COALESCE((commuting_within * growth + inflow) / NULLIF(commuting_within + inflow_in_pref + inflow_other_pref, 0), 1) AS workplace_growth
FROM flow
