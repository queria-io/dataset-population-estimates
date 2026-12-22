{# 町丁・字等の 2020 年の人口のうち、施設等の世帯 (寮・病院・社会施設など) にいる人の割合。
   国勢調査の小地域集計の一般世帯人員 (households_by_size_and_small_area の 0070) を境界データの人口から引いて求める。
   一般世帯人員の無い町丁・字等 (秘匿など) は 0。 #}
WITH area AS (
    SELECT key_code, SUM(population) AS population
    FROM {{ ref('stg_small_area') }}
    GROUP BY key_code
),

general AS (
    SELECT area_code AS key_code, SUM(value) AS general_members
    FROM e_stat.census.households_by_size_and_small_area
    WHERE item_code = '0070'
    GROUP BY area_code
)

SELECT
    a.key_code,
    COALESCE(GREATEST(a.population - g.general_members, 0) / NULLIF(a.population, 0), 0) AS institution_share
FROM area AS a
LEFT JOIN general AS g ON g.key_code = a.key_code
