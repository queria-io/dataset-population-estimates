{# future_population.small_area_future を市区町村ごとに合計すると、元の将来推計人口とほぼ一致すること。
   2020 年に生きている世代は町丁の国勢調査の人口から進めるので、国勢調査と推計の 2020 年の差の分だけずれる。
   2020 年より後に生まれた世代は推計をそのまま配るので一致する。 #}
WITH estimated AS (
    SELECT
        CASE
            WHEN city_code IN (SELECT city_code FROM {{ ref('raw_future_population') }}) THEN city_code
            ELSE LEFT(city_code, 2) || '999'
        END AS city_code,
        year,
        SUM(population_exact) AS estimated
    FROM {{ ref('small_area_future') }}
    GROUP BY ALL
),

projected AS (
    SELECT city_code, year, SUM(population) AS projected
    FROM {{ ref('raw_future_population') }}
    GROUP BY ALL
)

SELECT e.city_code, e.year, e.estimated, p.projected
FROM estimated AS e
INNER JOIN projected AS p ON e.city_code = p.city_code AND e.year = p.year
WHERE ABS(e.estimated - p.projected) > GREATEST(0.02 * p.projected, 50)
