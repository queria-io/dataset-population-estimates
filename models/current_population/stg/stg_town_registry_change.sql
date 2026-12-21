{# 町丁別の住民基本台帳がある地域の、国勢調査の町丁・字等ごとの住基の増減 (その年の1月1日 ÷ 2021 年1月1日)。
   いまは東京都 (pref_tokyo.stats.town_population) だけ。

   住基の町丁には国勢調査の町丁・字等のコードが無いので、区市町村ごとに名前で照合する。
   名前は両方を同じ規則で正規化する: 全角の数字と括弧を半角に、空白を除き、括弧書き
   (「(住居表示未実施地区)」など) と先頭の「大字」を除き、丁目の漢数字を算用数字に、「ケ」を「ヶ」にする。
   同じ区市町村で正規化した名前が同じ住基の行は足す。年ごとに照合するので、町名が変わった町丁は
   変わった年から照合できなくなる。 #}

WITH registry AS (
    SELECT year, city_code, street_address AS name, population_total AS population
    FROM pref_tokyo.stats.town_population
    WHERE row_type = '町丁'
      AND year >= 2021
),

census AS (
    SELECT key_code, ANY_VALUE(city_code) AS city_code, ANY_VALUE(area_name) AS name
    FROM {{ ref('stg_small_area') }}
    WHERE city_code IN (SELECT DISTINCT city_code FROM registry)
    GROUP BY key_code
),

names AS (
    SELECT DISTINCT name FROM registry
    UNION
    SELECT DISTINCT name FROM census
),

-- 1〜49 の漢数字 (「一」「十」「二十三」…)
kanji AS (
    SELECT
        n,
        CASE WHEN n >= 20 THEN SUBSTR('一二三四五六七八九', n // 10, 1) ELSE '' END
            || CASE WHEN n >= 10 THEN '十' ELSE '' END
            || CASE WHEN n % 10 > 0 THEN SUBSTR('一二三四五六七八九', n % 10, 1) ELSE '' END AS k
    FROM range(1, 50) AS t(n)
),

stripped AS (
    SELECT
        name,
        REGEXP_REPLACE(
            REGEXP_REPLACE(
                REPLACE(REPLACE(TRANSLATE(name, '０１２３４５６７８９（）', '0123456789()'), ' ', ''), '　', ''),
                '\([^)]*\)', '', 'g'
            ),
            '^大字', ''
        ) AS s
    FROM names
),

normalized AS (
    SELECT
        s.name,
        REPLACE(
            CASE
                WHEN k.n IS NULL THEN s.s
                ELSE REGEXP_REPLACE(s.s, '[一二三四五六七八九十]+丁目', k.n || '丁目')
            END,
            'ケ', 'ヶ'
        ) AS name_norm
    FROM stripped AS s
    LEFT JOIN kanji AS k ON k.k = REGEXP_EXTRACT(s.s, '([一二三四五六七八九十]+)丁目', 1)
),

registry_norm AS (
    SELECT r.year, r.city_code, n.name_norm, SUM(r.population) AS population
    FROM registry AS r
    INNER JOIN normalized AS n ON n.name = r.name
    GROUP BY ALL
)

SELECT
    c.key_code,
    r.year,
    r.population / f.population AS change
FROM census AS c
INNER JOIN normalized AS n ON n.name = c.name
INNER JOIN registry_norm AS r ON r.city_code = c.city_code AND r.name_norm = n.name_norm
INNER JOIN registry_norm AS f ON f.year = 2021 AND f.city_code = c.city_code AND f.name_norm = n.name_norm
WHERE f.population > 0
