{# daytime.population_by_mesh_250m_annual は 250m メッシュ × 年で 1 行。全国の昼間人口は町丁・字等別の合計と、
   メッシュに分ける割合は町丁・字等ごとに足して 1 と一致する。 #}
WITH mesh AS (
    SELECT year, SUM(daytime_population) AS population
    FROM {{ ref('daytime_population_by_mesh_250m_annual') }}
    GROUP BY year
),

town AS (
    SELECT year, SUM(daytime_population) AS population
    FROM {{ ref('daytime_population_by_small_area_annual') }}
    GROUP BY year
)

SELECT 'unique' AS check_name, CONCAT_WS(' ', mesh_code, year) AS detail
FROM {{ ref('daytime_population_by_mesh_250m_annual') }}
GROUP BY mesh_code, year
HAVING COUNT(*) > 1
UNION ALL
SELECT 'total', CONCAT_WS(' ', year, m.population, t.population)
FROM town AS t
LEFT JOIN mesh AS m USING (year)
WHERE m.population IS NULL OR ABS(m.population / t.population - 1) > 0.0001
UNION ALL
SELECT 'share', key_code
FROM {{ ref('int_small_area_mesh_workplace_share') }}
GROUP BY key_code
HAVING ABS(SUM(share) - 1) > 1e-6
