{# 市区町村 × 所有の関係ごとの、推計に使う年収階級別の世帯の割合。income_share から、この順に選ぶ。
   主世帯数が household_income_min_households 以上の最初のものを使い、どれも足りなければ都道府県。
     1. その市区町村 (政令指定都市は区) の行
     2. 住宅・土地統計調査に載らない町村は、都道府県から載る市区町村を引いた残り
     3. 都道府県
   share_level は選んだ分布の地域 (municipality・ward・remainder・prefecture)。 #}
WITH groups AS (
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
    FROM (SELECT DISTINCT city_code FROM {{ ref('stg_small_area') }}) AS c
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
        ORDER BY CASE WHEN c.group_households >= {{ var('household_income_min_households') }} THEN c.priority ELSE 9 END, c.priority DESC
    ) = 1
)

SELECT c.city_code, c.tenure_group, c.share_level, s.income_class_code, s.share
FROM chosen AS c
INNER JOIN {{ ref('income_share') }} AS s
    ON c.share_area = s.area AND c.share_level = s.area_level AND c.tenure_group = s.tenure_group
