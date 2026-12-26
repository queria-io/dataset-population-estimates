{# 市区町村 × 男女 × 年齢階級 × 職業大分類の就業者数 (令和2年国勢調査、住んでいる市区町村)。e_stat から読む。
   年齢階級は stg_leisure_population と同じ符号。 #}
SELECT
    area_code AS city_code,
    sex_code,
    LEAST(2 + (age_class_code::INTEGER - 1) // 2, 8)::VARCHAR AS age_class_code,
    occupation_code,
    SUM(employed_persons) AS employed_persons
FROM e_stat.census.employed_persons_by_occupation_and_city
WHERE sex_code IN ('1', '2')
  AND age_class_code BETWEEN '01' AND '17'
  AND occupation_code <> '0'
GROUP BY ALL
