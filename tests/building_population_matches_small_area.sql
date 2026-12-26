{# buildings.population_by_building の人口を年 × 町丁・字等で足すと、国勢調査の人口 (令和2年の境界に移した値) に一致する。
   建物が 1 棟も無い町丁・字等は表に出ないので比べない。 #}
WITH estimate AS (
    SELECT year, key_code, SUM(population_exact) AS population
    FROM {{ ref('buildings_population_by_building') }}
    GROUP BY ALL
),

census AS (
    SELECT x.year, x.key_code, SUM(t.population * x.share) AS population
    FROM {{ ref('stg_small_area_population') }} AS t
    INNER JOIN {{ ref('stg_small_area_crosswalk') }} AS x USING (year, area_code)
    GROUP BY ALL
)

SELECT e.year, e.key_code, e.population, c.population AS census_population
FROM estimate AS e
INNER JOIN census AS c USING (year, key_code)
WHERE ABS(e.population - c.population) > 0.01
