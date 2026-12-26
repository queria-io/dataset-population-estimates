{# 国勢調査の年ごとの町丁・字等の人口と世帯数を、2020年の境界にそろえる。2020年は公表値のまま #}
WITH rebased AS (
    SELECT
        s.key_code,
        SUM(a.population * s.share) AS population,
        SUM(a.households * s.share) AS households,
        MAX(s.boundary_match) AS boundary_match
    FROM {{ ref('int_small_area_share_2015') }} AS s
    INNER JOIN {{ ref('stg_small_area_2015') }} AS a ON a.key_code = s.key_code_2015
    GROUP BY s.key_code
),

years AS (
    SELECT 2015 AS year, b.* EXCLUDE (geometry, population, households), COALESCE(r.population, 0) AS population, COALESCE(r.households, 0) AS households, COALESCE(r.boundary_match, 0) AS boundary_match
    FROM {{ ref('stg_small_area_2020') }} AS b
    LEFT JOIN rebased AS r ON r.key_code = b.key_code
    UNION ALL
    SELECT 2020 AS year, * EXCLUDE (geometry, population, households), population, households, 1 AS boundary_match
    FROM {{ ref('stg_small_area_2020') }}
)

SELECT
    year,
    key_code,
    city_code,
    prefecture,
    city_and_county,
    area_name,
    ROUND(population, 1) AS population,
    ROUND(households, 1) AS households,
    ROUND(boundary_match, 3) AS boundary_match
FROM years
ORDER BY year, key_code
