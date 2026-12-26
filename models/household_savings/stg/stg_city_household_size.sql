{# 市区町村 (政令指定都市は区) の一般世帯数と、世帯人員が 1 人の世帯数 (令和7年国勢調査)。e_stat から読む。 #}
SELECT
    area_code,
    area_name,
    SUM(value) FILTER (WHERE item_code = '0010') AS general_households,
    SUM(value) FILTER (WHERE item_code = '0020') AS one_person_households
FROM e_stat.census.households_by_size_and_small_area_2025
WHERE area_level = 'municipality'
  AND item_code IN ('0010', '0020')
GROUP BY ALL
