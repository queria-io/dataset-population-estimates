{# 町丁・字等 × 住宅の所有の関係 (tenure_group) ごとの、住宅に住む一般世帯数 (令和2年国勢調査)。
   owned (持ち家)、private_rented (民営借家)、other_rented (公営・UR・公社の借家と給与住宅、間借り)。

   国勢調査で秘匿になった町丁・字等は 0 で、その世帯は同じ市区町村の中の合算先 (同じ字の別の丁目、
   字そのもの、字の外の町丁・字等) に入る。合算先が 9 桁の字で境界に無いときは、字の世帯から丁目の
   合計を引いた残りを、境界データの丁目の人口 (人口が無ければ面積) で配る。境界に丁目が 1 つも無い字の世帯は配り先が無く抜ける。 #}
WITH area AS (
    SELECT
        key_code,
        ANY_VALUE(city_code) AS city_code,
        SUM(ST_Area(geometry)) AS area_size,
        SUM(population) AS population
    FROM {{ ref('stg_small_area') }}
    GROUP BY key_code
),

census AS (
    SELECT key_code, item_code, SUM(value) AS value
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
)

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
