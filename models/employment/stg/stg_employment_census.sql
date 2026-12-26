{# 市区町村 × 産業大分類の民営の従業者数を、経済センサスの年ごとに並べる。1 行が 市区町村 × 産業 × 調査。
   2012〜2021 年は社会・人口統計体系 (C2208 + 産業。廃置分合を処理した値で、2012 年の調査は 2011 年度に入る)、
   2024 年は令和6年経済センサス‐基礎調査の参考表。参考表の総数には外国の会社と法人でない団体を足す。
   市区町村は 2024 年の調査のもの。政令指定都市は市、東京都は区。値が無い所は 0 とみなす。 #}
WITH survey(source_year, census_date) AS (
    VALUES (2011, DATE '2012-02-01'), (2014, DATE '2014-07-01'), (2016, DATE '2016-06-01'), (2021, DATE '2021-06-01'), (2024, DATE '2024-06-01')
),

industry(industry_code, item_code) AS (
    VALUES ('AB', 'C220831'), ('C', 'C220835'), ('D', 'C220836'), ('E', 'C220837'), ('F', 'C220838'), ('G', 'C220839'),
        ('H', 'C220840'), ('I', 'C220841'), ('J', 'C220844'), ('K', 'C220845'), ('L', 'C220846'), ('M', 'C220847'),
        ('N', 'C220848'), ('O', 'C220849'), ('P', 'C220850'), ('Q', 'C220851'), ('R', 'C220852')
),

latest AS (
    SELECT area_code AS city_code, industry_code, ANY_VALUE(industry_name) AS industry_name, SUM(employees) AS employees
    FROM e_stat.economic_census.establishments_by_industry_and_city_2024
    WHERE organization_code IN ('0', 'S1', 'S2')
      AND industry_code IN (SELECT industry_code FROM industry)
      AND (area_level = 'municipality' AND area_code <> '13100' OR parent_area = '13100' AND area_code <> '13199')
    GROUP BY ALL
),

past AS (
    SELECT s.area_code AS city_code, i.industry_code, s.year AS source_year, SUM(s.value) AS employees
    FROM e_stat.social_demographic_statistics.economic_base_by_city_annual AS s
    INNER JOIN industry AS i ON i.item_code = s.item_code
    GROUP BY ALL
)

SELECT
    l.city_code,
    l.industry_code,
    l.industry_name,
    y.census_date,
    COALESCE(CASE WHEN y.source_year = 2024 THEN l.employees ELSE p.employees END, 0) AS employees
FROM latest AS l
CROSS JOIN survey AS y
LEFT JOIN past AS p ON p.city_code = l.city_code AND p.industry_code = l.industry_code AND p.source_year = y.source_year
