{#- 国勢調査の年 (year) ごとに、建物 1 棟ごとに町丁・字等の世帯と人口を配った値 (250m メッシュに合わせる前)。
   配り方は buildings_population_by_building の説明の 1・2。
   建築年がその年より後の建物には配らない。町丁・字等は令和2年の境界で、令和7年の値は stg_small_area_crosswalk で移す。
   計算に要る列だけを持つ hidden のテーブルにして、250m メッシュに合わせる処理のメモリを減らす。
    year は国勢調査の年。年ごとに別のモデル (int_building_allocation_<年>) で作り、1 つのクエリの一時ファイルを減らす。 -#}
{% macro building_allocation(year) %}
WITH building AS (
    SELECT
        y.year, b.gml_id, b.city_code, b.key_code, b.mesh_code,
        b.building_class, b.storey_class, b.floor_area_m2, b.residential_weight
    FROM {{ ref('int_buildings') }} AS b
    CROSS JOIN (SELECT {{ year }} AS year) AS y
    WHERE COALESCE(b.year_of_construction, 0) <= y.year
),

covered_city AS (
    SELECT DISTINCT city_code FROM building
),

census_all AS (
    SELECT x.year, x.key_code, t.building_class, SUM(t.households * x.share) AS households
    FROM {{ ref('stg_small_area_building_type') }} AS t
    INNER JOIN {{ ref('stg_small_area_crosswalk') }} AS x USING (year, area_code)
    WHERE t.year = {{ year }}
    GROUP BY ALL
),

census AS (
    SELECT * FROM census_all
    WHERE LEFT(key_code, 5) IN (SELECT city_code FROM covered_city)
      AND households > 0
),

small_area_all AS (
    SELECT x.year, x.key_code, SUM(t.population * x.share) AS population
    FROM {{ ref('stg_small_area_population') }} AS t
    INNER JOIN {{ ref('stg_small_area_crosswalk') }} AS x USING (year, area_code)
    WHERE t.year = {{ year }}
    GROUP BY ALL
),

small_area AS (
    SELECT * FROM small_area_all
    WHERE LEFT(key_code, 5) IN (SELECT city_code FROM covered_city)
),

-- 町丁・字等ごとに、どの段の建物があるか
area_pool AS (
    SELECT
        year,
        key_code,
        BOOL_OR(building_class NOT IN ('unknown', 'other')) AS has_residential,
        BOOL_OR(building_class = 'unknown') AS has_unknown,
        AVG(CASE WHEN building_class = 'unknown' THEN 1.0 ELSE 0.0 END) AS unknown_share
    FROM building
    GROUP BY year, key_code
),

-- 町丁・字等 × 建て方ごとの建物の数と延床面積
class_stock AS (
    SELECT year, key_code, building_class, COUNT(*) AS buildings, SUM(floor_area_m2) AS floor_area_m2
    FROM building
    GROUP BY year, key_code, building_class
),

-- 世帯を配る先の段を、町丁・字等 × 建て方ごとに決める。
-- 同じ建て方の建物が世帯に比べて少ないとき (用途の調べが一部だけ・用途の付け違い) は、似た建物も加える (similar_buildings)
census_tier AS (
    SELECT
        c.year,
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
    INNER JOIN area_pool AS p ON c.year = p.year AND c.key_code = p.key_code
    LEFT JOIN class_stock AS k ON c.year = k.year AND c.key_code = k.key_code AND c.building_class = k.building_class
),

candidate AS (
    SELECT
        t.year,
        t.key_code,
        t.building_class AS census_class,
        t.households,
        t.allocation,
        b.gml_id,
        CASE
            WHEN t.allocation = 'building_class' AND t.building_class = 'detached' THEN 1.0
            -- 地理院の建物は住宅らしさを掛ける (PLATEAU の建物は 1)
            ELSE COALESCE(b.floor_area_m2, 0) * b.residential_weight
        END AS weight
    FROM census_tier AS t
    INNER JOIN building AS b
        ON b.year = t.year
       AND b.key_code = t.key_code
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
        year,
        gml_id,
        key_code,
        census_class,
        allocation,
        households * COALESCE(
            weight / NULLIF(SUM(weight) OVER (PARTITION BY year, key_code, census_class), 0),
            1.0 / COUNT(*) OVER (PARTITION BY year, key_code, census_class)
        ) AS households
    FROM candidate
),

-- 都道府県ごとの 1 世帯あたり人員の重み (一戸建・共同住宅)。
-- 主世帯の 9 割以上が一戸建 (共同住宅) の町丁・字等の、人口 ÷ 主世帯数。
-- そういう町丁・字等が少ない都道府県は全国の値を使う
pure_area AS (
    SELECT
        s.year,
        LEFT(s.key_code, 2) AS prefecture_code,
        SUM(s.population) AS population,
        COALESCE(SUM(c.households) FILTER (WHERE c.building_class = 'detached'), 0) AS detached,
        COALESCE(SUM(c.households) FILTER (WHERE c.building_class <> 'detached'), 0) AS apartment
    FROM small_area_all AS s
    INNER JOIN census_all AS c ON s.year = c.year AND s.key_code = c.key_code
    GROUP BY s.year, s.key_code
    HAVING SUM(c.households) >= {{ var('buildings_pure_area_min_households') }}
),

size_by_prefecture AS (
    SELECT
        year,
        prefecture_code,
        SUM(population) FILTER (WHERE detached >= 0.9 * (detached + apartment))
            / SUM(detached + apartment) FILTER (WHERE detached >= 0.9 * (detached + apartment)) AS detached,
        COUNT(*) FILTER (WHERE detached >= 0.9 * (detached + apartment)) AS detached_areas,
        SUM(population) FILTER (WHERE apartment >= 0.9 * (detached + apartment))
            / SUM(detached + apartment) FILTER (WHERE apartment >= 0.9 * (detached + apartment)) AS apartment,
        COUNT(*) FILTER (WHERE apartment >= 0.9 * (detached + apartment)) AS apartment_areas
    FROM pure_area
    GROUP BY year, ROLLUP (prefecture_code)
),

household_size AS (
    SELECT
        p.year,
        p.prefecture_code,
        CASE WHEN p.detached_areas >= {{ var('buildings_pure_area_min_areas') }} THEN p.detached ELSE n.detached END AS detached,
        CASE WHEN p.apartment_areas >= {{ var('buildings_pure_area_min_areas') }} THEN p.apartment ELSE n.apartment END AS apartment
    FROM size_by_prefecture AS p
    INNER JOIN (SELECT year, detached, apartment FROM size_by_prefecture WHERE prefecture_code IS NULL) AS n
        ON p.year = n.year
    WHERE p.prefecture_code IS NOT NULL
),

weighted AS (
    SELECT
        h.*,
        h.households * CASE WHEN h.census_class = 'detached' THEN z.detached ELSE z.apartment END AS person_weight
    FROM household_share AS h
    INNER JOIN household_size AS z ON h.year = z.year AND LEFT(h.key_code, 2) = z.prefecture_code
),

population_share AS (
    SELECT
        w.year,
        w.gml_id,
        w.key_code,
        w.census_class,
        w.allocation,
        w.households,
        s.population * w.person_weight / NULLIF(SUM(w.person_weight) OVER (PARTITION BY w.year, w.key_code), 0) AS population
    FROM weighted AS w
    LEFT JOIN small_area AS s ON w.year = s.year AND w.key_code = s.key_code
),

-- 世帯の無い町丁・字等の人口
no_household_population AS (
    SELECT
        b.year,
        b.gml_id,
        b.key_code,
        CAST(NULL AS VARCHAR) AS census_class,
        'any_building' AS allocation,
        0.0 AS households,
        s.population * COALESCE(
            b.floor_area_m2 / NULLIF(SUM(b.floor_area_m2) OVER (PARTITION BY b.year, b.key_code), 0),
            1.0 / COUNT(*) OVER (PARTITION BY b.year, b.key_code)
        ) AS population
    FROM building AS b
    INNER JOIN small_area AS s ON b.year = s.year AND b.key_code = s.key_code
    WHERE s.population > 0
      AND NOT EXISTS (SELECT 1 FROM census AS c WHERE c.year = b.year AND c.key_code = b.key_code)
),

per_building AS (
    SELECT
        year,
        gml_id,
        SUM(households) AS households,
        SUM(population) AS population,
        ARG_MIN(allocation, CASE allocation
            WHEN 'building_class' THEN 1 WHEN 'similar_buildings' THEN 2
            WHEN 'residential' THEN 3 WHEN 'unknown_usage' THEN 4 ELSE 5 END
        ) AS allocation
    FROM (
        SELECT year, gml_id, households, population, allocation FROM population_share
        UNION ALL
        SELECT year, gml_id, households, population, allocation FROM no_household_population
    )
    GROUP BY year, gml_id
)

SELECT
    p.year,
    p.gml_id,
    b.key_code,
    b.mesh_code,
    p.households,
    p.population::DOUBLE AS population,
    p.allocation
FROM per_building AS p
INNER JOIN building AS b ON p.year = b.year AND p.gml_id = b.gml_id
{% endmacro %}
