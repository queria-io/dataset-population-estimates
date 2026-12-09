{# 国勢調査で秘匿の丁目を合算した 9 桁の字は境界に無い。その字の住宅に住む一般世帯が、
   字の下の丁目へ配られて残っていること。境界に丁目が 1 つも無い字は配り先が無いので見ない
   (2020 年は小樽市の 1 字・2 世帯だけ)。 #}
WITH parent AS (
    SELECT key_code, SUM(value) AS total
    FROM {{ ref('stg_small_area_tenure') }}
    WHERE LENGTH(key_code) = 9 AND item_code = '0010'
        AND key_code NOT IN (SELECT key_code FROM {{ ref('stg_small_area') }})
        AND key_code IN (SELECT LEFT(key_code, 9) FROM {{ ref('stg_small_area') }} WHERE LENGTH(key_code) = 11)
    GROUP BY key_code
),

children AS (
    SELECT LEFT(key_code, 9) AS parent, SUM(general_households) AS total
    FROM (SELECT DISTINCT key_code, general_households FROM {{ ref('household_income_households_by_small_area') }})
    WHERE LENGTH(key_code) = 11
    GROUP BY 1
)

SELECT p.key_code, p.total, c.total AS estimated
FROM parent AS p
LEFT JOIN children AS c ON p.key_code = c.parent
WHERE p.total > 0 AND COALESCE(c.total, 0) < p.total - 1
