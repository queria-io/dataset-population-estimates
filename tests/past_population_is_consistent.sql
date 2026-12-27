{# past_population.population_by_small_area は年 × 町丁・字等で 1 行。都道府県の合計は国勢調査の合計と一致し、
   境界の変わらない町丁・字等の 2015 年の人口は公表値と全体で 1% 以内の差に収まる。 #}
WITH published AS (
    SELECT 2015 AS year, prefecture_code, SUM(population) AS population FROM {{ ref('stg_small_area_2015') }} GROUP BY ALL
    UNION ALL
    SELECT 2020, prefecture_code, SUM(population) FROM {{ ref('stg_small_area_2020') }} GROUP BY ALL
),

estimated AS (
    SELECT year, LEFT(city_code, 2) AS prefecture_code, SUM(population) AS population
    FROM {{ ref('past_population_population_by_small_area') }}
    GROUP BY ALL
),

unchanged AS (
    SELECT SUM(ABS(e.population - a.population)) / SUM(a.population) AS gap
    FROM {{ ref('past_population_population_by_small_area') }} AS e
    INNER JOIN {{ ref('stg_small_area_2015') }} AS a ON a.key_code = e.key_code
    WHERE e.year = 2015 AND e.boundary_match > 0.95
)

SELECT 'unique' AS check_name, key_code AS detail
FROM {{ ref('past_population_population_by_small_area') }}
GROUP BY year, key_code
HAVING COUNT(*) > 1
UNION ALL
SELECT 'prefecture total', CONCAT_WS(' ', p.year, p.prefecture_code, p.population, e.population)
FROM published AS p
LEFT JOIN estimated AS e USING (year, prefecture_code)
-- 小数第1位に丸めた分の差
WHERE ABS(COALESCE(e.population, 0) - p.population) > 100
UNION ALL
SELECT 'unchanged', gap::VARCHAR FROM unchanged WHERE gap > 0.01
