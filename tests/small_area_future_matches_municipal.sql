{# future_population.population_by_small_area を市区町村ごとに合計すると、元の将来推計人口と一致すること。
   町丁の 2020 年の男女・年齢別の人口を市区町村の推計に合わせてから進めるので、浮動小数の誤差の範囲で一致する。
   2020 年に人口の無い男女・年齢の階級がある市区町村だけは、その階級の分だけずれうるので 1 人まで許す。 #}
WITH estimated AS (
    SELECT
        CASE
            WHEN city_code IN (SELECT city_code FROM {{ ref('stg_future_population') }}) THEN city_code
            ELSE LEFT(city_code, 2) || '999'
        END AS city_code,
        year,
        SUM(population_exact) AS estimated
    FROM {{ ref('future_population_population_by_small_area') }}
    GROUP BY ALL
),

projected AS (
    SELECT city_code, year, SUM(population) AS projected
    FROM {{ ref('stg_future_population') }}
    GROUP BY ALL
)

SELECT e.city_code, e.year, e.estimated, p.projected
FROM estimated AS e
INNER JOIN projected AS p ON e.city_code = p.city_code AND e.year = p.year
WHERE ABS(e.estimated - p.projected) > GREATEST(0.001 * p.projected, 1)
