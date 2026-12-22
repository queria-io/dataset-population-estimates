{# 建物ごとの世帯数と人口を、250m メッシュの人口にも合わせた値。buildings_population_by_building の説明の 3。
   年齢の構成 (int_building_age_share) がこの人口を使うので、hidden のテーブルに分ける。 #}


WITH allocation AS (
    SELECT * FROM {{ ref('int_building_allocation') }}
),

small_area AS (
    SELECT key_code, SUM(population) AS population
    FROM {{ ref('stg_small_area') }}
    GROUP BY key_code
),

-- 3. 250m メッシュの人口にも合わせる。メッシュの人口に合わせる倍率 (1 回に 1/4〜4 倍まで) を掛け、
--    町丁・字等の人口に合わせ直す、を繰り返す。最後は町丁・字等に合わせるので、町丁・字等の合計は一致したまま
rake_0 AS (
    SELECT gml_id, key_code, mesh_code, population FROM allocation
),
{% for i in range(var('buildings_mesh_rake_iterations')) %}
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
    LEFT JOIN small_area AS s ON r.key_code = s.key_code
),
{% endfor %}

-- 世帯数は人口と同じ倍率で動かし、町丁・字等の世帯数の合計に合わせ直す
scaled_households AS (
    SELECT
        r.gml_id,
        r.key_code,
        r.population,
        m.allocation,
        m.households AS households_before,
        m.households * COALESCE(r.population / NULLIF(m.population, 0), 1.0) AS households_scaled
    FROM rake_{{ var('buildings_mesh_rake_iterations') }} AS r
    INNER JOIN allocation AS m ON r.gml_id = m.gml_id
),

located AS (
    SELECT
        gml_id,
        key_code,
        population,
        allocation,
        COALESCE(
            households_scaled * SUM(households_before) OVER (PARTITION BY key_code)
                / NULLIF(SUM(households_scaled) OVER (PARTITION BY key_code), 0),
            households_before
        ) AS households
    FROM scaled_households
)

SELECT gml_id, key_code, population, households, allocation
FROM located
