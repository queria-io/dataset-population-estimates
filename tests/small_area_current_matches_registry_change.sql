{# current_population.population_by_small_area を市区町村 x 年で合計すると、2020 年の町丁の一般世帯の人の合計に
   住民基本台帳のその年と 2021 年の比を男女・5歳階級ごとに掛け、施設等の世帯の人 (2020 年のまま) を足したものと一致すること。
   住基にその年と 2021 年の行があり、2021 年の階級に 0 人の無い市区町村だけを見る。 #}
WITH registry AS (
    SELECT * FROM {{ ref('stg_registry_population_by_age') }} WHERE area_level = 'municipality'
),

ratio AS (
    SELECT r.city_code, r.year, r.sex_code, r.band, r.population / f.population AS ratio
    FROM registry AS r
    INNER JOIN registry AS f ON f.year = 2021 AND f.city_code = r.city_code
        AND f.sex_code = r.sex_code AND f.band = r.band
    WHERE f.population > 0
),

complete AS (
    SELECT city_code, year FROM ratio GROUP BY ALL HAVING COUNT(*) = 32
),

base AS (
    SELECT c.city_code, c.sex_code, c.band, SUM(c.population * (1 - i.institution_share)) AS population
    FROM {{ ref('int_small_area_cohort') }} AS c
    INNER JOIN {{ ref('int_small_area_institution') }} AS i ON i.key_code = c.key_code
    WHERE c.year = 2020
    GROUP BY ALL
),

fixed AS (
    SELECT c.city_code, SUM(c.population * i.institution_share) AS population
    FROM {{ ref('int_small_area_cohort') }} AS c
    INNER JOIN {{ ref('int_small_area_institution') }} AS i ON i.key_code = c.key_code
    WHERE c.year = 2020
    GROUP BY ALL
),

expected AS (
    SELECT r.city_code, r.year, SUM(b.population * r.ratio) + ANY_VALUE(f.population) AS expected
    FROM ratio AS r
    INNER JOIN complete AS c ON c.city_code = r.city_code AND c.year = r.year
    INNER JOIN base AS b ON b.city_code = r.city_code AND b.sex_code = r.sex_code AND b.band = r.band
    INNER JOIN fixed AS f ON f.city_code = r.city_code
    GROUP BY r.city_code, r.year
),

estimated AS (
    SELECT city_code, year, SUM(population_exact) AS estimated
    FROM {{ ref('current_population_population_by_small_area') }}
    GROUP BY ALL
)

SELECT e.city_code, e.year, e.estimated, x.expected
FROM expected AS x
INNER JOIN estimated AS e ON e.city_code = x.city_code AND e.year = x.year
WHERE ABS(e.estimated - x.expected) > GREATEST(0.001 * x.expected, 1)
