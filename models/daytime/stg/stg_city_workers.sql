{# 市区町村 × 男女 × 年齢 4 区分 × 産業大分類の、そこで働く人 (令和2年国勢調査)。e_stat から読む。
   産業の符号は経済センサスにそろえる (農林漁業は AB、分類不能は全産業の AS)。 #}
SELECT
    area_code AS city_code,
    sex_code,
    CASE WHEN age_class_code <= '02' THEN '2' WHEN age_class_code <= '06' THEN '3' WHEN age_class_code <= '10' THEN '4' ELSE '5' END AS age_class_code,
    CASE WHEN industry_code IN ('A', 'B') THEN 'AB' WHEN industry_code = 'T' THEN 'AS' ELSE industry_code END AS industry_code,
    SUM(employed_persons) AS workers
FROM e_stat.census.employed_persons_by_industry_and_workplace_city
WHERE sex_code IN ('1', '2')
  AND age_class_code BETWEEN '01' AND '17'
  AND LENGTH(industry_code) = 1 AND industry_code <> '0'
  AND area_level IN ('city', 'ward', 'town_village')
GROUP BY ALL
