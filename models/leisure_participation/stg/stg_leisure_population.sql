{# 市区町村 (政令指定都市は区) × 男女 × 年齢階級の 10 歳以上の人口 (令和2年国勢調査)。e_stat から読む。
   age_class_code は社会生活基本調査の年齢階級: 1 = 10〜14歳、2 = 15〜24歳 から10歳ごと、7 = 65〜74歳、8 = 75歳以上。 #}
WITH population AS (
    SELECT area_code, item_code, CAST(item_code AS INTEGER) % 200 AS item, value
    FROM e_stat.census.population_by_age_and_small_area
    WHERE area_level = 'municipality'
      AND (item_code BETWEEN '0240' AND '0360' OR item_code BETWEEN '0440' AND '0560' OR item_code IN ('0400', '0600'))
)

SELECT
    area_code AS city_code,
    SUBSTR(area_code, 1, 2) AS prefecture_code,
    CASE WHEN item_code < '0410' THEN '1' ELSE '2' END AS sex_code,
    (CASE WHEN item = 0 THEN 8 ELSE 1 + (item - 30) // 20 END)::VARCHAR AS age_class_code,
    SUM(value) AS population
FROM population
-- 政令指定都市は区の行があるので市の行を除く
WHERE area_code IN (SELECT area_code FROM e_stat.census.employed_persons_by_occupation_and_city WHERE area_level IN ('ward', 'town_village')
    OR area_level = 'city' AND area_code NOT IN (SELECT parent_area FROM e_stat.census.employed_persons_by_occupation_and_city WHERE area_level = 'ward'))
GROUP BY ALL
