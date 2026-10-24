{# 住宅・土地統計調査の年収10階級ごとの、1世帯当たり1か月間の消費支出 (全国)。

   全国家計構造調査の年収階級 (100万円未満と、50万円刻み、2000万円以上) を、住宅・土地統計調査の
   10階級に束ねる。束ねるときは世帯数分布 (推計世帯数) で加重平均する。10階級の境界は
   家計構造調査の境界とすべて重なるので、階級をまたいで割ることは無い。 #}
WITH classes AS (
    SELECT DISTINCT income_class_code, income_class, income_lower, income_upper
    FROM {{ ref('raw_housing_survey') }}
),

survey AS (
    SELECT * FROM {{ ref('raw_household_spending') }}
),

mapped AS (
    SELECT c.income_class_code, s.income_class_code AS survey_class_code, s.item_code, s.item_name, s.expenditure, s.households
    FROM survey AS s
    INNER JOIN classes AS c
        ON COALESCE(s.income_lower, 0) >= COALESCE(c.income_lower, 0)
        AND (c.income_upper IS NULL OR s.income_upper <= c.income_upper)
)

SELECT
    m.income_class_code,
    c.income_class,
    m.item_code,
    ANY_VALUE(m.item_name) AS item_name,
    SUM(m.expenditure * m.households) / SUM(m.households) AS expenditure,
    COUNT(*) AS survey_classes
FROM mapped AS m
INNER JOIN classes AS c ON m.income_class_code = c.income_class_code
GROUP BY m.income_class_code, c.income_class, m.item_code
