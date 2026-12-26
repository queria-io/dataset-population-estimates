{# 市区町村 × 男女 × 年齢階級の昼間人口 (令和2年国勢調査) を、そこで働く人・通学する人・それ以外に分ける。e_stat から読む。
   それ以外は、従業も通学もしていない人と、労働力状態が分からない人。年齢の分からない人は age_band が NULL。
   15歳未満の就業者 (全国で173人) は通学する人に入れる。 #}
SELECT
    area_code AS city_code,
    sex_code,
    CASE WHEN age_class_code <= '13' THEN age_class_code WHEN age_class_code <= '18' THEN '14' END AS age_band,
    SUM(population) AS population,
    SUM(CASE WHEN age_class_code = '01' THEN 0 ELSE employed_persons END) AS workers,
    SUM(students + CASE WHEN age_class_code = '01' THEN employed_persons ELSE 0 END) AS students
FROM e_stat.census.daytime_population_by_age_and_city
WHERE location_code = '1'
  AND sex_code IN ('1', '2')
  AND age_class_code BETWEEN '01' AND '19'
  AND area_level IN ('city', 'ward', 'town_village')
GROUP BY ALL
