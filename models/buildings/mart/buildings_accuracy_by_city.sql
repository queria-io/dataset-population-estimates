{# 市区町村ごとの、建物ごとの推計の元データと精度。
   - 覆い具合: 国勢調査の人口 (令和2年の境界に移した値) のうち建物に配れた人口の割合と、建物の元データ (PLATEAU・地理院) の棟数
   - 精度 (令和2年だけ): 250m メッシュに合わせる前の人口 (int_building_allocation) を 250m メッシュで足し、
     国勢調査の 250m メッシュの人口 (秘匿・合算の無いメッシュ) と比べる。推計の人口が 0 より大きく、その 95% 以上が 1 つの市区町村に入るメッシュだけを、その市区町村で数える。
     wape は Σ|推計 − 国勢調査| ÷ Σ国勢調査。65 歳以上は合わせた後の推計 (population_65_over) を同じように比べる。
     令和7年の 250m メッシュはまだ公表されていないので、令和7年の行の精度は NULL。 #}
{% set year = 2020 %}

WITH census AS (
    SELECT x.year, LEFT(x.key_code, 5) AS city_code, SUM(t.population * x.share) AS census_population
    FROM {{ ref('stg_small_area_population') }} AS t
    INNER JOIN {{ ref('stg_small_area_crosswalk') }} AS x USING (year, area_code)
    GROUP BY ALL
),

estimate AS (
    SELECT
        year,
        LEFT(key_code, 5) AS city_code,
        SUM(population_exact) AS population,
        COUNT(*) AS buildings,
        COUNT(*) FILTER (WHERE source = 'plateau') AS plateau_buildings,
        COUNT(*) FILTER (WHERE source = 'gsi') AS gsi_buildings
    FROM {{ ref('buildings_population_by_building') }}
    GROUP BY ALL
),

mesh_estimate AS (
    SELECT
        a.mesh_code,
        LEFT(a.key_code, 5) AS city_code,
        SUM(a.population) AS population,
        SUM(b.population_65_over) AS population_65_over
    FROM {{ ref('int_building_allocation') }} AS a
    INNER JOIN {{ ref('buildings_population_by_building') }} AS b USING (year, gml_id)
    WHERE a.year = {{ year }}
    GROUP BY ALL
),

mesh_city AS (
    SELECT mesh_code, city_code, population, population_65_over
    FROM mesh_estimate
    QUALIFY SUM(population) OVER (PARTITION BY mesh_code) > 0
        AND population >= 0.95 * SUM(population) OVER (PARTITION BY mesh_code)
),

mesh_census AS (
    SELECT
        mesh_code,
        SUM(value) FILTER (WHERE item_code = '0010') AS population,
        SUM(value) FILTER (WHERE item_code = '0190') AS population_65_over
    FROM e_stat.census.population_by_mesh_250m
    WHERE item_code IN ('0010', '0190')
      -- 秘匿・合算の無いメッシュ (合算のメッシュは隣のメッシュの人口を含み、秘匿のメッシュは内訳が無い)
      AND cat02 = '1'
    GROUP BY mesh_code
),

accuracy AS (
    SELECT
        e.city_code,
        COUNT(*) AS meshes,
        SUM(c.population) AS mesh_census_population,
        SUM(ABS(e.population - c.population)) / NULLIF(SUM(c.population), 0) AS wape,
        CORR(e.population, c.population) AS correlation,
        SUM(ABS(e.population_65_over - c.population_65_over)) / NULLIF(SUM(c.population_65_over), 0) AS wape_65_over
    FROM mesh_city AS e
    INNER JOIN mesh_census AS c USING (mesh_code)
    GROUP BY e.city_code
)

SELECT
    c.year,
    c.city_code,
    c.census_population,
    COALESCE(e.population, 0) AS allocated_population,
    COALESCE(e.population, 0) / NULLIF(c.census_population, 0) AS allocated_share,
    COALESCE(e.buildings, 0) AS buildings,
    COALESCE(e.plateau_buildings, 0) AS plateau_buildings,
    COALESCE(e.gsi_buildings, 0) AS gsi_buildings,
    CASE WHEN c.year = {{ year }} THEN a.meshes END AS meshes,
    CASE WHEN c.year = {{ year }} THEN a.mesh_census_population END AS mesh_census_population,
    CASE WHEN c.year = {{ year }} THEN a.wape END AS wape,
    CASE WHEN c.year = {{ year }} THEN a.correlation END AS correlation,
    CASE WHEN c.year = {{ year }} THEN a.wape_65_over END AS wape_65_over
FROM census AS c
LEFT JOIN estimate AS e USING (year, city_code)
LEFT JOIN accuracy AS a USING (city_code)
ORDER BY c.year, c.city_code
