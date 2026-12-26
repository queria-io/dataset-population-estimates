{# int_small_area_census_2025 の合計が、都道府県ごとに令和7年国勢調査の人口と一致し、負の値が無いこと。
   浜松市の区は令和2年と令和7年で違うので、市区町村ではなく都道府県で見る。 #}
WITH census AS (
    SELECT LEFT(area_code, 2) AS prefecture_code, SUM(population) AS population
    FROM e_stat.census.population_and_households_by_small_area_2025
    WHERE area_level = 'municipality'
    GROUP BY ALL
),

moved AS (
    SELECT LEFT(city_code, 2) AS prefecture_code, SUM(population) AS population, MIN(population) AS smallest
    FROM {{ ref('int_small_area_census_2025') }}
    GROUP BY ALL
)

SELECT c.prefecture_code, c.population, m.population AS moved
FROM census AS c
LEFT JOIN moved AS m ON m.prefecture_code = c.prefecture_code
WHERE m.population IS NULL OR ABS(m.population - c.population) > 1 OR m.smallest < 0
