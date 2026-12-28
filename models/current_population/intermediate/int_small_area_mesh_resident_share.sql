{# 町丁・字等の人口を 250m メッシュに分ける割合。建物ごとの推計人口 (2020 年) を年齢 3 区分と 75 歳以上に分けて足し、
   町丁・字等の中で 1 になるようにする。推計人口のある建物が無い町丁・字等は、中の 1 点のメッシュに全員を置く。 #}
WITH building AS (
    SELECT
        key_code, mesh_code,
        SUM(population_exact) AS total,
        SUM(population_under_15) AS under_15,
        SUM(population_15_64) AS from_15_to_64,
        SUM(population_65_over) AS over_65,
        SUM(population_75_over) AS over_75
    FROM {{ ref('int_building_estimate') }}
    WHERE year = {{ var('buildings_reference_year') }}
      AND population_exact > 0
    GROUP BY ALL
)

SELECT
    key_code, mesh_code,
    total / SUM(total) OVER area AS total,
    COALESCE(under_15 / NULLIF(SUM(under_15) OVER area, 0), total / SUM(total) OVER area) AS under_15,
    COALESCE(from_15_to_64 / NULLIF(SUM(from_15_to_64) OVER area, 0), total / SUM(total) OVER area) AS from_15_to_64,
    COALESCE(over_65 / NULLIF(SUM(over_65) OVER area, 0), total / SUM(total) OVER area) AS over_65,
    COALESCE(over_75 / NULLIF(SUM(over_75) OVER area, 0), total / SUM(total) OVER area) AS over_75
FROM building
WINDOW area AS (PARTITION BY key_code)
UNION ALL
-- 境界は 1 つの町丁・字等が複数の多角形に分かれるので、人口の一番多い多角形の点を使う
SELECT key_code, {{ mesh_250m_code('ST_Y(point)', 'ST_X(point)') }} AS mesh_code, 1, 1, 1, 1, 1
FROM (
    SELECT key_code, ARG_MAX(ST_PointOnSurface(geometry), COALESCE(population, 0)) AS point
    FROM {{ ref('stg_small_area') }}
    WHERE key_code NOT IN (SELECT key_code FROM building)
    GROUP BY key_code
)
