{# 令和7年国勢調査 (2025 年10月1日) の町丁・字等の5歳階級別人口を、令和2年の境界の町丁・字等 (key_code) に移した値。
   同じ時点の、2020 年から進めた推計 (expected。2025 年と 2026 年の1月1日の間を日数で内分した値) も持つ。

   1. コードも名前も同じ町丁・字等があれば、その人口を使う (method = 'code')。
   2. 残りは、同じ市区町村の同じ名前の町丁・字等の人口を使う ('name')。区の再編でコードが変わった浜松市は、市の中で探す。
      令和2年と令和7年で同じコードが別の町丁を指すことがあるので、コードより先に名前で探す。
   3. 残りは、コードだけが同じ町丁・字等の人口を使う ('renamed')。
   4. 残りの令和2年の町丁・字等が、令和7年に丁目などに分かれていれば、分かれた先のうち 1〜3 で使っていないものの
      人口の和を使う ('split')。
   5. 令和2年に無い丁目 (「南大谷一丁目」) が残っていれば、名前から「N丁目」を除いた町 (「南大谷」) の人口に足す。住居表示の
      実施で町の一部が新しい丁目になると、町の行には残りの区域の人口だけが載るため (int_town_registry_change と同じ)。
   6. 1〜5 で決まらなかった令和7年の町丁・字等 (住居表示の実施などでできた町丁) の人口は、市区町村ごとにまとめ、
      決まった人口が expected より少ない町丁・字等に、足りない人数の比で配る。新しい町丁ができると、元の町丁の人口が
      減るため。足りない人数の合計を超えた分は、expected の比で配る。令和2年にだけある町丁・字等は、足りない人数が
      expected の全員になる ('allocated')。
   市区町村の合計は、令和7年国勢調査の人口と一致する。

   年齢の割合は、1〜4 で決まった町丁・字等の令和7年の割合を使う。秘匿などで無ければ expected の割合を使う。 #}
WITH expected AS (
    SELECT
        key_code, city_code, band,
        SUM(population * CASE year
            WHEN 2025 THEN DATE_DIFF('day', DATE '2025-10-01', DATE '2026-01-01')
            ELSE DATE_DIFF('day', DATE '2025-01-01', DATE '2025-10-01')
        END) / DATE_DIFF('day', DATE '2025-01-01', DATE '2026-01-01') AS population
    FROM {{ ref('int_small_area_current_from_2020') }}
    WHERE year IN (2025, 2026)
    GROUP BY ALL
),

census AS (
    SELECT area_code, area_name, area_level, LEFT(area_code, 5) AS city_code, population
    FROM e_stat.census.population_and_households_by_small_area_2025
),

-- 令和2年の市区町村。令和7年に同じコードが無ければ (浜松市の区)、市の名前までを使う
area AS (
    SELECT
        a.key_code,
        a.city_code,
        CASE WHEN c.city_code IS NOT NULL THEN a.city_code ELSE LEFT(a.city_code, 2) || REGEXP_EXTRACT(a.city_and_county, '^(.+市)', 1) END AS city_group,
        CASE WHEN c.city_code IS NOT NULL THEN a.city_and_county ELSE REGEXP_EXTRACT(a.city_and_county, '^(.+市)', 1) END || a.area_name AS name,
        CASE WHEN c.city_code IS NOT NULL THEN a.city_and_county ELSE REGEXP_EXTRACT(a.city_and_county, '^(.+市)', 1) END
            || REGEXP_REPLACE(a.area_name, '^.*大字', '') AS base,
        a.population
    FROM (
        SELECT
            key_code,
            ANY_VALUE(city_code) AS city_code,
            ANY_VALUE(city_and_county) AS city_and_county,
            ANY_VALUE(area_name) AS area_name,
            SUM(population) AS population
        FROM {{ ref('stg_small_area') }}
        GROUP BY key_code
    ) AS a
    LEFT JOIN census AS c ON c.area_level = 'municipality' AND c.city_code = a.city_code
),

-- 令和7年の町丁・字等。丁目などに分かれた町は、町の行を除いて丁目の行だけを使う
census_area AS (
    SELECT
        c.area_code,
        c.population,
        CASE WHEN a.city_code IS NOT NULL THEN c.city_code ELSE LEFT(c.city_code, 2) || REGEXP_EXTRACT(c.area_name, '^(.+?市)', 1) END AS city_group,
        CASE WHEN a.city_code IS NOT NULL THEN c.area_name ELSE REGEXP_REPLACE(c.area_name, '^(.+?市)[^市区]+区', '\1') END AS name
    FROM census AS c
    LEFT JOIN (SELECT DISTINCT city_code FROM area) AS a ON a.city_code = c.city_code
    WHERE c.area_level = 'small_area_detail'
       OR (c.area_level = 'small_area' AND c.area_code NOT IN (SELECT LEFT(area_code, 9) FROM census WHERE area_level = 'small_area_detail'))
),

-- 1. コードも名前も同じ
matched_code AS (
    SELECT a.key_code, a.city_group, c.area_code, c.population, 'code' AS method
    FROM area AS a
    INNER JOIN census_area AS c ON c.area_code = a.key_code AND c.name = a.name
),

area_rest AS (
    SELECT * FROM area WHERE key_code NOT IN (SELECT key_code FROM matched_code)
),

census_rest AS (
    SELECT * FROM census_area WHERE area_code NOT IN (SELECT area_code FROM matched_code)
),

-- 2. 名前が同じ。残った町丁・字等の中で、両方の年に 1 つずつのときだけ使う
matched_name AS (
    SELECT a.key_code, a.city_group, c.area_code, c.population, 'name' AS method
    FROM (SELECT * FROM area_rest QUALIFY COUNT(*) OVER (PARTITION BY city_group, name) = 1) AS a
    INNER JOIN (SELECT * FROM census_rest QUALIFY COUNT(*) OVER (PARTITION BY city_group, name) = 1) AS c
        ON c.city_group = a.city_group AND c.name = a.name
),

-- 3. 名前が変わり、コードが同じ
matched_renamed AS (
    SELECT a.key_code, a.city_group, c.area_code, c.population, 'renamed' AS method
    FROM area_rest AS a
    INNER JOIN census_rest AS c ON c.area_code = a.key_code
    WHERE a.key_code NOT IN (SELECT key_code FROM matched_name)
      AND c.area_code NOT IN (SELECT area_code FROM matched_name)
),

-- 4. 令和7年に丁目などに分かれた町。年齢は町の行 (丁目の合計) の割合を使うので、area_code は町のコードにする
matched_split AS (
    SELECT a.key_code, a.city_group, a.key_code AS area_code, SUM(c.population) AS population, 'split' AS method
    FROM area_rest AS a
    INNER JOIN census_rest AS c ON LEFT(c.area_code, 9) = a.key_code AND c.area_code <> a.key_code
    WHERE a.key_code NOT IN (SELECT key_code FROM matched_name)
      AND c.area_code NOT IN (SELECT area_code FROM matched_name UNION ALL SELECT area_code FROM matched_renamed)
    GROUP BY a.key_code, a.city_group
),

matched AS (
    SELECT * FROM matched_code
    UNION ALL
    SELECT * FROM matched_name
    UNION ALL
    SELECT * FROM matched_renamed
    UNION ALL
    SELECT * FROM matched_split
),

-- 5. 令和2年に無い丁目。当てはまる町が複数あれば、2020 年の人口が最も多い町に足す
new_chome AS (
    SELECT p.key_code, SUM(c.population) AS population
    FROM census_rest AS c
    INNER JOIN (
        SELECT * FROM area QUALIFY ROW_NUMBER() OVER (PARTITION BY city_group, base ORDER BY population DESC, key_code) = 1
    ) AS p ON p.city_group = c.city_group AND p.base = REGEXP_REPLACE(c.name, '[一二三四五六七八九十]+丁目$', '')
    WHERE c.name LIKE '%丁目'
      AND c.area_code NOT IN (SELECT area_code FROM matched_name UNION ALL SELECT area_code FROM matched_renamed)
      AND LEFT(c.area_code, 9) NOT IN (SELECT key_code FROM matched_split)
    GROUP BY p.key_code
),

city_total AS (
    SELECT city_group, SUM(population) AS population FROM census_area GROUP BY city_group
),

expected_total AS (
    SELECT key_code, SUM(population) AS population FROM expected GROUP BY key_code
),

town AS (
    SELECT
        a.key_code, a.city_group, m.area_code, COALESCE(m.method, 'allocated') AS method,
        COALESCE(m.population, 0) + COALESCE(n.population, 0) AS matched, e.population AS expected,
        GREATEST(e.population - COALESCE(m.population, 0) - COALESCE(n.population, 0), 0) AS shortage
    FROM area AS a
    INNER JOIN expected_total AS e ON e.key_code = a.key_code
    LEFT JOIN matched AS m ON m.key_code = a.key_code
    LEFT JOIN new_chome AS n ON n.key_code = a.key_code
),

rest AS (
    SELECT
        t.city_group,
        GREATEST(ANY_VALUE(c.population) - SUM(t.matched), 0) AS rest,
        SUM(t.shortage) AS shortage,
        SUM(t.expected) AS expected
    FROM town AS t
    INNER JOIN city_total AS c ON c.city_group = t.city_group
    GROUP BY t.city_group
),

total AS (
    SELECT
        t.key_code, t.area_code, t.method,
        t.matched
            + COALESCE(t.shortage * LEAST(r.rest / NULLIF(r.shortage, 0), 1), 0)
            + COALESCE(t.expected / NULLIF(r.expected, 0) * GREATEST(r.rest - r.shortage, 0), 0) AS population
    FROM town AS t
    INNER JOIN rest AS r ON r.city_group = t.city_group
),

age AS (
    SELECT area_code, band, SUM(population) AS population
    FROM {{ ref('stg_small_area_age_by_year') }}
    WHERE year = 2025
    GROUP BY ALL
)

SELECT
    e.key_code,
    e.city_code,
    e.band,
    t.method,
    e.population AS expected,
    t.population * COALESCE(
        g.population / NULLIF(SUM(g.population) OVER town, 0),
        e.population / NULLIF(SUM(e.population) OVER town, 0),
        c.population / SUM(c.population) OVER town
    ) AS population
FROM expected AS e
INNER JOIN total AS t ON t.key_code = e.key_code
LEFT JOIN age AS g ON g.area_code = t.area_code AND g.band = e.band
-- 2020 年に人がいなかった町丁・字等で、令和7年の年齢も秘匿なら、都道府県の年齢の割合を使う
INNER JOIN (SELECT LEFT(city_code, 2) AS prefecture_code, band, SUM(population) AS population FROM expected GROUP BY ALL) AS c
    ON c.prefecture_code = LEFT(e.city_code, 2) AND c.band = e.band
WINDOW town AS (PARTITION BY e.key_code)
