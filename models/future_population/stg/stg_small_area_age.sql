{# 町丁・字等の男女・5歳階級別人口 (令和2年国勢調査)。e_stat から読む。
   item_code を男女 (1 男 / 2 女) と band (0 = 0〜4歳 … 14 = 70〜74歳、15 = 75歳以上) に読み替える。 #}
SELECT
    area_code AS key_code,
    CASE WHEN item_code < '0410' THEN '1' ELSE '2' END AS sex_code,
    CASE WHEN item_code IN ('0400', '0600') THEN 15 ELSE (CAST(item_code AS INTEGER) % 200 - 20) // 10 END AS band,
    value AS population
FROM e_stat.census.population_by_age_and_small_area
WHERE LENGTH(area_code) IN (9, 11)
  AND (item_code BETWEEN '0220' AND '0360' OR item_code BETWEEN '0420' AND '0560' OR item_code IN ('0400', '0600'))
