{# 市区町村の昼間人口の内訳 (社会・人口統計体系 A6101〜A6107、2020 年)。e_stat から読む。 #}
SELECT area AS city_code, cat01, value
FROM e_stat.ssds.a_municipal_population
WHERE year = 2020
  AND cat01 IN ('A1101', 'A6101', 'A6102', 'A6103', 'A6104', 'A6105', 'A6106', 'A6107')
