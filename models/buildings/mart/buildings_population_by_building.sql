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

WITH building AS (
    SELECT * FROM {{ ref('stg_plateau_buildings') }}
    UNION ALL BY NAME
    SELECT * FROM {{ ref('stg_gsi_buildings') }}
),

covered_city AS (
    SELECT DISTINCT city_code FROM building
),

census AS (
    SELECT key_code, building_class, households
    FROM {{ ref('stg_small_area_building_type') }}
    WHERE LEFT(key_code, 5) IN (SELECT city_code FROM covered_city)
      AND households > 0
),

small_area AS (
    SELECT key_code, SUM(population) AS population
    FROM {{ ref('stg_small_area') }}
    WHERE LEFT(key_code, 5) IN (SELECT city_code FROM covered_city)
    GROUP BY key_code
),

-- 町丁・字等ごとに、どの段の建物があるか
area_pool AS (
    SELECT
        key_code,
        BOOL_OR(building_class NOT IN ('unknown', 'other')) AS has_residential,
        BOOL_OR(building_class = 'unknown') AS has_unknown,
        AVG(CASE WHEN building_class = 'unknown' THEN 1.0 ELSE 0.0 END) AS unknown_share
    FROM building
    GROUP BY key_code
),

-- 町丁・字等 × 建て方ごとの建物の数と延床面積
class_stock AS (
    SELECT key_code, building_class, COUNT(*) AS buildings, SUM(floor_area_m2) AS floor_area_m2
    FROM building
    GROUP BY key_code, building_class
),

-- 世帯を配る先の段を、町丁・字等 × 建て方ごとに決める。
-- 同じ建て方の建物が世帯に比べて少ないとき (用途の調べが一部だけ・用途の付け違い) は、似た建物も加える (similar_buildings)
census_tier AS (
    SELECT
        c.key_code,
        c.building_class,
        c.households,
        CASE
            WHEN k.buildings IS NULL THEN
                CASE
                    WHEN p.has_residential THEN 'residential'
                    WHEN p.has_unknown THEN 'unknown_usage'
                    ELSE 'any_building'
                END
            WHEN (c.building_class = 'detached'
                    AND k.buildings >= {{ var('buildings_detached_min_buildings_per_household') }} * c.households)
                OR (c.building_class <> 'detached'
                    AND k.floor_area_m2 >= {{ var('buildings_apartment_min_floor_area_per_household') }} * c.households)
                THEN 'building_class'
            ELSE 'similar_buildings'
        END AS allocation,
        p.unknown_share
    FROM census AS c
    INNER JOIN area_pool AS p ON c.key_code = p.key_code
    LEFT JOIN class_stock AS k ON c.key_code = k.key_code AND c.building_class = k.building_class
),

candidate AS (
    SELECT
        t.key_code,
        t.building_class AS census_class,
        t.households,
        t.allocation,
        b.gml_id,
        CASE
            WHEN t.allocation = 'building_class' AND t.building_class = 'detached' THEN 1.0
            ELSE COALESCE(b.floor_area_m2, 0)
        END AS weight
    FROM census_tier AS t
    INNER JOIN building AS b
        ON b.key_code = t.key_code
       AND (
            (t.allocation = 'building_class' AND b.building_class = t.building_class)
            OR (t.allocation = 'similar_buildings' AND (
                b.building_class = t.building_class
                -- 階数が共同住宅の区分に合う住宅 (3 階以上)
                OR (t.building_class IN ('apartment_3_5', 'apartment_6_10', 'apartment_11_over')
                    AND b.building_class = 'detached' AND b.storey_class = t.building_class)
                -- 用途不明の建物が多い町丁・字等の用途不明の建物
                OR (b.building_class = 'unknown'
                    AND t.unknown_share >= {{ var('buildings_similar_min_unknown_share') }})
            ))
            OR (t.allocation = 'residential' AND b.building_class NOT IN ('unknown', 'other'))
            OR (t.allocation = 'unknown_usage' AND b.building_class = 'unknown')
            OR t.allocation = 'any_building'
       )
),

household_share AS (
    SELECT
        gml_id,
        key_code,
        census_class,
        allocation,
        households * COALESCE(
            weight / NULLIF(SUM(weight) OVER (PARTITION BY key_code, census_class), 0),
            1.0 / COUNT(*) OVER (PARTITION BY key_code, census_class)
        ) AS households
    FROM candidate
),

-- 都道府県ごとの 1 世帯あたり人員の重み (一戸建・共同住宅)。
-- 主世帯の 9 割以上が一戸建 (共同住宅) の町丁・字等の、人口 ÷ 主世帯数。
-- そういう町丁・字等が少ない都道府県は全国の値を使う
pure_area AS (
    SELECT
        LEFT(s.key_code, 2) AS prefecture_code,
        SUM(s.population) AS population,
        COALESCE(SUM(c.households) FILTER (WHERE c.building_class = 'detached'), 0) AS detached,
        COALESCE(SUM(c.households) FILTER (WHERE c.building_class <> 'detached'), 0) AS apartment
    FROM {{ ref('stg_small_area') }} AS s
    INNER JOIN {{ ref('stg_small_area_building_type') }} AS c ON s.key_code = c.key_code
    GROUP BY s.key_code
    HAVING SUM(c.households) >= {{ var('buildings_pure_area_min_households') }}
),

size_by_prefecture AS (
    SELECT
        prefecture_code,
        SUM(population) FILTER (WHERE detached >= 0.9 * (detached + apartment))
            / SUM(detached + apartment) FILTER (WHERE detached >= 0.9 * (detached + apartment)) AS detached,
        COUNT(*) FILTER (WHERE detached >= 0.9 * (detached + apartment)) AS detached_areas,
        SUM(population) FILTER (WHERE apartment >= 0.9 * (detached + apartment))
            / SUM(detached + apartment) FILTER (WHERE apartment >= 0.9 * (detached + apartment)) AS apartment,
        COUNT(*) FILTER (WHERE apartment >= 0.9 * (detached + apartment)) AS apartment_areas
    FROM pure_area
    GROUP BY ROLLUP (prefecture_code)
),

household_size AS (
    SELECT
        p.prefecture_code,
        CASE WHEN p.detached_areas >= {{ var('buildings_pure_area_min_areas') }} THEN p.detached ELSE n.detached END AS detached,
        CASE WHEN p.apartment_areas >= {{ var('buildings_pure_area_min_areas') }} THEN p.apartment ELSE n.apartment END AS apartment
    FROM size_by_prefecture AS p
    CROSS JOIN (SELECT detached, apartment FROM size_by_prefecture WHERE prefecture_code IS NULL) AS n
    WHERE p.prefecture_code IS NOT NULL
),

weighted AS (
    SELECT
        h.*,
        h.households * CASE WHEN h.census_class = 'detached' THEN z.detached ELSE z.apartment END AS person_weight
    FROM household_share AS h
    INNER JOIN household_size AS z ON LEFT(h.key_code, 2) = z.prefecture_code
),

population_share AS (
    SELECT
        w.gml_id,
        w.key_code,
        w.census_class,
        w.allocation,
        w.households,
        s.population * w.person_weight / NULLIF(SUM(w.person_weight) OVER (PARTITION BY w.key_code), 0) AS population
    FROM weighted AS w
    LEFT JOIN small_area AS s ON w.key_code = s.key_code
),

-- 世帯の無い町丁・字等の人口
no_household_population AS (
    SELECT
        b.gml_id,
        b.key_code,
        CAST(NULL AS VARCHAR) AS census_class,
        'any_building' AS allocation,
        0.0 AS households,
        s.population * COALESCE(
            b.floor_area_m2 / NULLIF(SUM(b.floor_area_m2) OVER (PARTITION BY b.key_code), 0),
            1.0 / COUNT(*) OVER (PARTITION BY b.key_code)
        ) AS population
    FROM building AS b
    INNER JOIN small_area AS s ON b.key_code = s.key_code
    WHERE s.population > 0
      AND b.key_code NOT IN (SELECT key_code FROM census)
),

per_building AS (
    SELECT
        gml_id,
        SUM(households) AS households,
        SUM(population) AS population,
        ARG_MIN(allocation, CASE allocation
            WHEN 'building_class' THEN 1 WHEN 'similar_buildings' THEN 2
            WHEN 'residential' THEN 3 WHEN 'unknown_usage' THEN 4 ELSE 5 END
        ) AS allocation
    FROM (
        SELECT gml_id, households, population, allocation FROM population_share
        UNION ALL
        SELECT gml_id, households, population, allocation FROM no_household_population
    )
    GROUP BY gml_id
),

-- 建物の代表点の 250m メッシュ
meshed AS (
    SELECT
        b.*,
        {{ mesh_250m_code('b.latitude', 'b.longitude') }} AS mesh_code,
        p.households,
        p.population,
        p.allocation
    FROM per_building AS p
    INNER JOIN building AS b ON p.gml_id = b.gml_id
),

-- 3. 250m メッシュの人口にも合わせる。メッシュの人口に合わせる倍率 (1 回に 1/4〜4 倍まで) を掛け、
--    町丁・字等の人口に合わせ直す、を繰り返す。最後は町丁・字等に合わせるので、町丁・字等の合計は一致したまま
rake_0 AS (
    SELECT * REPLACE (population::DOUBLE AS population) FROM meshed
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
        r.*,
        m.households AS households_before,
        m.households * COALESCE(r.population / NULLIF(m.population, 0), 1.0) AS households_scaled
    FROM rake_{{ var('buildings_mesh_rake_iterations') }} AS r
    INNER JOIN meshed AS m ON r.gml_id = m.gml_id
),

located AS (
    SELECT
        * REPLACE (
            COALESCE(
                households_scaled * SUM(households_before) OVER (PARTITION BY key_code)
                    / NULLIF(SUM(households_scaled) OVER (PARTITION BY key_code), 0),
                households_before
            ) AS households
        )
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
ORDER BY city_code, key_code, gml_id
