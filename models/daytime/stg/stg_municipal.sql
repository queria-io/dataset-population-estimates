{# 市区町村の昼間人口の内訳 (社会・人口統計体系 A6101〜A6107、2020 年)。e_stat から読む。 #}
SELECT area_code AS city_code, item_code, value
FROM e_stat.social_demographic_statistics.population_and_households_by_city_annual
WHERE year = 2020
  AND item_code IN ('A1101', 'A6101', 'A6102', 'A6103', 'A6104', 'A6105', 'A6106', 'A6107')
