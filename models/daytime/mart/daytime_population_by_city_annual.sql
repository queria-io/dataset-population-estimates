{# 市区町村別の各年1月1日の昼間人口。作り方は municipal_daytime_annual。 #}
WITH name AS (
    SELECT city_code, ANY_VALUE(prefecture) AS prefecture, ANY_VALUE(city_and_county) AS city_and_county
    FROM {{ ref('stg_small_area') }}
    GROUP BY city_code
)

SELECT
    d.city_code,
    n.prefecture,
    n.city_and_county,
    d.year,
    d.reference_date,
    ROUND(d.nighttime_population)::BIGINT AS nighttime_population,
    ROUND(d.daytime_population)::BIGINT AS daytime_population,
    ROUND(d.daytime_population * 100 / NULLIF(d.nighttime_population, 0), 1) AS daytime_ratio,
    ROUND(d.outflow)::BIGINT AS outflow,
    ROUND(d.inflow)::BIGINT AS inflow,
    d.daytime_population_2020::BIGINT AS daytime_population_2020
FROM {{ ref('municipal_daytime_annual') }} AS d
INNER JOIN name AS n ON n.city_code = d.city_code
ORDER BY d.city_code, d.year
