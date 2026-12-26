{{ config(database='scratch') }}
{# 国勢調査の年 (year) ごとの、建物ごとの世帯数と人口を 250m メッシュの人口にも合わせた値。
   buildings_population_by_building の説明の 3。
   年齢の構成 (int_building_age_share) がこの人口を使うので、hidden のテーブルに分ける。 #}
{% set rake_year = 2020 %}
{% set n = var('buildings_mesh_rake_iterations') %}

WITH allocation AS (
    SELECT * FROM {{ ref('int_building_allocation') }}
),

small_area AS (
    SELECT x.year, x.key_code, SUM(t.population * x.share) AS population
    FROM {{ ref('stg_small_area_population') }} AS t
    INNER JOIN {{ ref('stg_small_area_crosswalk') }} AS x USING (year, area_code)
    GROUP BY ALL
),

-- 3. 令和2年は 250m メッシュの人口にも合わせる。メッシュの人口に合わせる倍率 (1 回に 1/4〜4 倍まで) を掛け、
--    町丁・字等の人口に合わせ直す、を繰り返す。最後は町丁・字等に合わせるので、町丁・字等の合計は一致したまま
rake_0 AS (
    SELECT year, gml_id, key_code, mesh_code, population FROM allocation WHERE year = {{ rake_year }}
),
{% for i in range(n) %}
rake_{{ i }}_mesh AS (
    SELECT
        r.* REPLACE (
            r.population * COALESCE(LEAST(GREATEST(
                m.population / NULLIF(SUM(r.population) OVER (PARTITION BY r.mesh_code), 0),
            0.25), 4.0), 1.0) AS population
        )
    FROM rake_{{ i }} AS r
    LEFT JOIN {{ ref('stg_mesh_250m_population') }} AS m ON r.mesh_code = m.mesh_code
),

rake_{{ i + 1 }} AS (
    SELECT
        r.* REPLACE (
            COALESCE(
                r.population * s.population / NULLIF(SUM(r.population) OVER (PARTITION BY r.key_code), 0),
                s.population / COUNT(*) OVER (PARTITION BY r.key_code)
            ) AS population
        )
    FROM rake_{{ i }}_mesh AS r
    LEFT JOIN small_area AS s ON r.year = s.year AND r.key_code = s.key_code
),
{% endfor %}

-- ほかの年は、令和2年にメッシュに合わせたときの建物ごとの倍率を掛け、町丁・字等の人口に合わせ直す。
-- 令和2年に無かった建物の倍率は 1
rake_factor AS (
    SELECT r.gml_id, r.population / NULLIF(a.population, 0) AS factor
    FROM rake_{{ n }} AS r
    INNER JOIN allocation AS a ON a.year = {{ rake_year }} AND r.gml_id = a.gml_id
),

carried AS (
    SELECT a.year, a.gml_id, a.key_code, a.population * COALESCE(f.factor, 1.0) AS population
    FROM allocation AS a
    LEFT JOIN rake_factor AS f USING (gml_id)
    WHERE a.year <> {{ rake_year }}
),

fitted AS (
    SELECT year, gml_id, key_code, population FROM rake_{{ n }}
    UNION ALL
    SELECT
        c.year,
        c.gml_id,
        c.key_code,
        COALESCE(
            c.population * s.population / NULLIF(SUM(c.population) OVER (PARTITION BY c.year, c.key_code), 0),
            s.population / COUNT(*) OVER (PARTITION BY c.year, c.key_code)
        ) AS population
    FROM carried AS c
    LEFT JOIN small_area AS s ON c.year = s.year AND c.key_code = s.key_code
),

-- 世帯数は人口と同じ倍率で動かし、町丁・字等の世帯数の合計に合わせ直す
scaled_households AS (
    SELECT
        r.year,
        r.gml_id,
        r.key_code,
        r.population,
        m.allocation,
        m.households AS households_before,
        m.households * COALESCE(r.population / NULLIF(m.population, 0), 1.0) AS households_scaled
    FROM fitted AS r
    INNER JOIN allocation AS m ON r.year = m.year AND r.gml_id = m.gml_id
),

located AS (
    SELECT
        year,
        gml_id,
        key_code,
        population,
        allocation,
        COALESCE(
            households_scaled * SUM(households_before) OVER (PARTITION BY year, key_code)
                / NULLIF(SUM(households_scaled) OVER (PARTITION BY year, key_code), 0),
            households_before
        ) AS households
    FROM scaled_households
)

SELECT year, gml_id, key_code, population, households, allocation
FROM located
