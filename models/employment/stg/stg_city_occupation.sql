{# 市区町村 × 男女 × 職業大分類の就業者数 (令和2年国勢調査、住んでいる市区町村) と、1人あたりの課税対象所得 (2022年度)。
   政令指定都市は市、東京都は特別区。就業者のいない町 (双葉町) は除く。 #}
WITH income AS (
    SELECT
        area_code,
        SUM(value) FILTER (WHERE item_code = 'C120110') AS taxable_income,
        SUM(value) FILTER (WHERE item_code = 'C120120') AS taxpayers
    FROM e_stat.social_demographic_statistics.economic_base_by_city_annual
    WHERE item_code IN ('C120110', 'C120120') AND year = 2022
    GROUP BY area_code
)

SELECT
    c.area_code AS city_code,
    SUBSTR(c.area_code, 1, 2) AS prefecture_code,
    c.sex_code,
    c.sex,
    c.occupation_code,
    c.employed_persons,
    i.taxable_income,
    i.taxpayers
FROM e_stat.census.employed_persons_by_occupation_and_city AS c
INNER JOIN income AS i ON i.area_code = c.area_code
WHERE c.sex_code IN ('1', '2')
  AND c.age_class_code = '00'
  AND c.occupation_code <> '0'
  AND (c.area_level IN ('city', 'town_village') AND c.area_code <> '13100' OR c.area_level = 'ward' AND c.area_code LIKE '131%')
QUALIFY SUM(c.employed_persons) OVER (PARTITION BY c.area_code) > 0
