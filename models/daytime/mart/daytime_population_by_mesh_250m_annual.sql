{# 250m メッシュ別の各年1月1日の昼間人口。町丁・字等の昼間人口 (small_area_daytime_annual) のうち、日中も残る人は
   建物ごとの推計人口の割合 (int_small_area_mesh_resident_share) で、集まる人は仕事や学校の建物の割合
   (int_small_area_mesh_workplace_share) でメッシュに分ける。夜間人口は current_population.population_by_mesh_250m の値。
   丸めて昼間人口も夜間人口も 0 人になるメッシュは行を作らない。 #}
WITH daytime AS (
    SELECT s.mesh_code, a.year, a.reference_date, a.staying * s.total AS population
    FROM {{ ref('small_area_daytime_annual') }} AS a
    INNER JOIN {{ ref('int_small_area_mesh_resident_share') }} AS s ON s.key_code = a.key_code
    WHERE a.staying > 0
    UNION ALL
    SELECT s.mesh_code, a.year, a.reference_date, a.gathering * s.share
    FROM {{ ref('small_area_daytime_annual') }} AS a
    INNER JOIN {{ ref('int_small_area_mesh_workplace_share') }} AS s ON s.key_code = a.key_code
    WHERE a.gathering > 0
),

combined AS (
    SELECT mesh_code, year, reference_date, 0 AS nighttime_population, population AS daytime_population FROM daytime
    UNION ALL
    SELECT mesh_code, year, reference_date, population, 0 FROM {{ ref('current_population_population_by_mesh_250m') }}
),

mesh AS (
    SELECT
        mesh_code,
        year,
        reference_date,
        ROUND(SUM(nighttime_population), 1) AS nighttime_population,
        ROUND(SUM(daytime_population), 1) AS daytime_population
    FROM combined
    GROUP BY ALL
)

SELECT mesh_code, LEFT(mesh_code, 4) AS mesh_80km_code, * EXCLUDE (mesh_code)
FROM mesh
WHERE nighttime_population > 0 OR daytime_population > 0
ORDER BY year, mesh_code
