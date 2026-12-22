{# 建物 1 棟ごとの世帯数と人口の推計。PLATEAU の建物がある市区町村だけ。
   建物は PLATEAU と、PLATEAU に無い地理院の建物 (stg_gsi_buildings、用途不明として扱う)。

   1. 世帯数: 町丁・字等の住宅の建て方別の主世帯数 (国勢調査) を、同じ町丁・字等の同じ建て方の建物に配る。
      一戸建 (detached) は 1 棟に同じ数ずつ、共同住宅は延床面積の比で配る。
      同じ建て方の建物が世帯に比べて少ないとき (一戸建は世帯数の 8 割に満たない棟数、共同住宅は 1 世帯 20 m² に
      満たない延床面積) は、似た建物も加えて延床面積の比で配る。似た建物は、共同住宅なら階数の区分が合う
      3 階以上の住宅、どの建て方でも用途不明の建物 (町丁・字等の建物の 2 割以上が用途不明のときだけ)。
      町丁・字等にその建て方の建物が無いときは、次の順で最初に見つかった建物に延床面積の比で配る。
        住宅の建物 (建て方を問わない) → 用途が不明の建物 → すべての建物
   2. 人口: 世帯数に、一戸建と共同住宅の 1 世帯あたり人員の重みを掛け、町丁・字等の人口に合わせて配る。
      重みは都道府県ごとに、主世帯の 9 割以上が一戸建 (共同住宅) の町丁・字等の人口 ÷ 主世帯数。
      町丁・字等の合計は国勢調査の人口に一致する。
      世帯の無い町丁・字等の人口 (施設の入所者など) は、その町丁・字等の建物に延床面積の比で配る。
   3. 250m メッシュ: 人口を 250m メッシュの人口 (国勢調査) と町丁・字等の人口の両方に近づくよう繰り返し合わせる。
      世帯数は人口と同じ倍率で動かし、町丁・字等の合計に合わせ直す。

   allocation は配り方: building_class (同じ建て方)、similar_buildings (同じ建て方と似た建物)、
   residential (住宅の建物)、unknown_usage (用途不明)、any_building (すべての建物)。1 棟に複数の配り方が重なったときは、先の順で最初のものを出す。 #}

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

SELECT
    gml_id,
    building_id,
    city_code,
    key_code,
    mesh_code,
    latitude,
    longitude,
    usage,
    source,
    building_class,
    storeys_above_ground,
    floor_area_m2,
    ROUND(households, 2) AS households,
    ROUND(population, 2) AS population,
    households AS households_exact,
    population AS population_exact,
    allocation
FROM located
INNER JOIN {{ ref('int_buildings') }} USING (gml_id, key_code)
ORDER BY city_code, key_code, gml_id
