{# 町丁・字等別・世帯の年間収入階級別の世帯数。

   町丁・字等の一般世帯を国勢調査の住宅の所有の関係で3つに分け、それぞれに、
   住宅・土地統計調査の市区町村の同じ所有の関係の年収分布を掛けて足す。
     世帯数(町丁, 年収) = Σ_所有の関係 世帯数(町丁, 所有の関係) × 割合(市区町村, 所有の関係, 年収)
   同じ市区町村の中でも、持ち家の多い町丁は高め、民営借家の多い町丁は低めに出る。
   市区町村の中で所有の関係が同じなら、年収の分布も同じだと仮定する。

   分布はこの順に選ぶ (income_share)。所有の関係ごとに、主世帯数が
   household_income_min_households 以上の最初のものを使い、どれも足りなければ都道府県。
     1. その市区町村 (政令指定都市は区) の行
     2. 住宅・土地統計調査に載らない町村は、都道府県から載る市区町村を引いた残り
     3. 都道府県

   世帯数は住宅に住む一般世帯 (国勢調査 2020年)。年収は住宅・土地統計調査 (2023年) の分布。
   年をまたいで組み合わせている。

   国勢調査で秘匿になった町丁・字等は 0 で、その世帯は同じ市区町村の中の合算先 (同じ字の別の丁目、
   字そのもの、字の外の町丁・字等) に入る。合算先が 9 桁の字で境界に無いときは、字の世帯から丁目の
   合計を引いた残りを、境界データの丁目の人口 (人口が無ければ面積) で配る。境界に丁目が 1 つも無い字の世帯は配り先が無く抜ける。
   秘匿の町丁・字等は cat02 = '3' の行で見分け、is_secret に出す。 #}
{% set min_households = var('household_income_min_households') %}

WITH area AS (
    SELECT
        key_code,
        ANY_VALUE(city_code) AS city_code,
        ANY_VALUE(prefecture) AS prefecture,
        ANY_VALUE(city_and_county) AS city_and_county,
        ANY_VALUE(area_name) AS area_name,
        SUM(ST_Area(geometry)) AS area_size,
        SUM(population) AS population
    FROM {{ ref('stg_small_area') }}
    GROUP BY key_code
),

census AS (
    SELECT key_code, item_code, SUM(value) AS value, BOOL_OR(cat02 = '3') AS is_secret
    FROM {{ ref('stg_small_area_tenure') }}
    GROUP BY key_code, item_code
),

-- 境界に無い 9 桁の字に残る、丁目に割り振られていない世帯
residual AS (
    SELECT p.key_code AS parent, p.item_code, GREATEST(p.value - COALESCE(SUM(c.value), 0), 0) AS value
    FROM census AS p
    LEFT JOIN census AS c
        ON LENGTH(c.key_code) = 11 AND LEFT(c.key_code, 9) = p.key_code AND c.item_code = p.item_code
    WHERE LENGTH(p.key_code) = 9 AND p.key_code NOT IN (SELECT key_code FROM area)
    GROUP BY p.key_code, p.item_code, p.value
),

weights AS (
    SELECT
        LEFT(key_code, 9) AS parent,
        key_code,
        COALESCE(
            population / NULLIF(SUM(population) OVER (PARTITION BY LEFT(key_code, 9)), 0),
            area_size / NULLIF(SUM(area_size) OVER (PARTITION BY LEFT(key_code, 9)), 0),
            1.0 / COUNT(*) OVER (PARTITION BY LEFT(key_code, 9))
        ) AS weight
    FROM area
    WHERE LENGTH(key_code) = 11
),

tenure AS (
    SELECT
        v.key_code,
        a.city_code,
        SUM(v.value) FILTER (WHERE v.item_code = '0010') AS total,
        SUM(v.value) FILTER (WHERE v.item_code = '0020') AS owned,
        SUM(v.value) FILTER (WHERE v.item_code = '0030') AS private_rented
    FROM (
        SELECT key_code, item_code, value FROM census
        UNION ALL
        SELECT w.key_code, r.item_code, r.value * w.weight
        FROM residual AS r
        INNER JOIN weights AS w ON r.parent = w.parent
    ) AS v
    INNER JOIN area AS a ON v.key_code = a.key_code
    GROUP BY v.key_code, a.city_code
),

counts AS (
    SELECT key_code, city_code, tenure_group, households
    FROM (
        SELECT
            key_code,
            city_code,
            COALESCE(owned, 0) AS owned,
            COALESCE(private_rented, 0) AS private_rented,
            GREATEST(COALESCE(total, 0) - COALESCE(owned, 0) - COALESCE(private_rented, 0), 0) AS other_rented
        FROM tenure
    ) UNPIVOT (households FOR tenure_group IN (owned, private_rented, other_rented))
),

groups AS (
    SELECT DISTINCT area, area_level, tenure_group, group_households
    FROM {{ ref('income_share') }}
    WHERE group_households > 0
),

candidates AS (
    SELECT
        c.city_code,
        g.tenure_group,
        g.area AS share_area,
        g.area_level AS share_level,
        g.group_households,
        CASE g.area_level WHEN 'remainder' THEN 2 WHEN 'prefecture' THEN 3 ELSE 1 END AS priority
    FROM (SELECT DISTINCT city_code FROM area) AS c
    INNER JOIN groups AS g
        ON (g.area = c.city_code AND g.area_level IN ('municipality', 'ward'))
        OR (g.area = LEFT(c.city_code, 2) || '000' AND g.area_level IN ('remainder', 'prefecture'))
),

listed AS (
    SELECT DISTINCT city_code FROM candidates WHERE priority = 1
),

chosen AS (
    SELECT c.*
    FROM candidates AS c
    -- 住宅・土地統計調査に載る市区町村には「残り」を使わない
    WHERE NOT (c.priority = 2 AND c.city_code IN (SELECT city_code FROM listed))
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY c.city_code, c.tenure_group
        ORDER BY CASE WHEN c.group_households >= {{ min_households }} THEN c.priority ELSE 9 END, c.priority DESC
    ) = 1
),

estimated AS (
    SELECT
        k.key_code,
        s.income_class_code,
        SUM(k.households * s.share) AS households
    FROM counts AS k
    INNER JOIN chosen AS ch ON k.city_code = ch.city_code AND k.tenure_group = ch.tenure_group
    INNER JOIN {{ ref('income_share') }} AS s
        ON ch.share_area = s.area AND ch.share_level = s.area_level AND ch.tenure_group = s.tenure_group
    GROUP BY ALL
),

quality AS (
    SELECT
        k.key_code,
        SUM(k.households) AS general_households,
        SUM(k.households) FILTER (WHERE ch.priority = 1) / NULLIF(SUM(k.households), 0) AS local_share_ratio,
        SUM(k.households) FILTER (WHERE ch.priority = 2) / NULLIF(SUM(k.households), 0) AS remainder_share_ratio
    FROM counts AS k
    LEFT JOIN chosen AS ch ON k.city_code = ch.city_code AND k.tenure_group = ch.tenure_group
    GROUP BY k.key_code
),

secret AS (
    SELECT DISTINCT key_code FROM census WHERE is_secret
),

classes AS (
    SELECT DISTINCT income_class_code, income_class, income_lower, income_upper
    FROM {{ ref('stg_housing_survey') }}
)

SELECT
    a.key_code,
    a.city_code,
    a.prefecture,
    a.city_and_county,
    a.area_name,
    e.income_class_code,
    cl.income_class,
    cl.income_lower,
    cl.income_upper,
    ROUND(e.households, 1) AS households,
    e.households AS households_exact,
    ROUND(q.general_households, 1) AS general_households,
    a.key_code IN (SELECT key_code FROM secret) AS is_secret,
    ROUND(e.households / NULLIF(q.general_households, 0), 4) AS households_share,
    ROUND(CASE WHEN q.general_households > 0 THEN COALESCE(q.local_share_ratio, 0) END, 3) AS local_share_ratio,
    ROUND(CASE WHEN q.general_households > 0 THEN COALESCE(q.remainder_share_ratio, 0) END, 3) AS remainder_share_ratio
FROM estimated AS e
INNER JOIN area AS a ON e.key_code = a.key_code
INNER JOIN quality AS q ON e.key_code = q.key_code
INNER JOIN classes AS cl ON e.income_class_code = cl.income_class_code
ORDER BY a.key_code, e.income_class_code
