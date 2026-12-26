{# 市区町村の人口が、2025 年と 2026 年の1月1日の間を日数で内分すると、令和7年国勢調査 (2025 年10月1日) の人口に近いこと。
   2025 年の値には 2020 年から進めた値も 15% 入るので、その分の差 (2020 年から進めた値の誤差の 15% × 約 1/4) を許す。 #}
WITH census AS (
    SELECT city_code, SUM(population) AS population FROM {{ ref('int_small_area_census_2025') }} GROUP BY city_code
),

estimated AS (
    SELECT
        city_code,
        SUM(population_exact * CASE year WHEN 2025 THEN 92 ELSE 273 END) / 365 AS population
    FROM {{ ref('current_population_population_by_small_area') }}
    WHERE year IN (2025, 2026)
    GROUP BY city_code
)

SELECT c.city_code, c.population, e.population AS estimated
FROM census AS c
LEFT JOIN estimated AS e ON e.city_code = c.city_code
WHERE e.population IS NULL OR ABS(e.population - c.population) > GREATEST(0.02 * c.population, 20)
