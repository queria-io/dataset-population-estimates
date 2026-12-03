{# 町丁・字等の男女・5歳階級別人口 (令和2年国勢調査)。e_stat から読む。
   cat01 を男女 (1 男 / 2 女) と band (0 = 0〜4歳 … 14 = 70〜74歳、15 = 75歳以上) に読み替える。 #}
SELECT
    area AS key_code,
    CASE WHEN cat01 < '0410' THEN '1' ELSE '2' END AS sex_code,
    CASE WHEN cat01 IN ('0400', '0600') THEN 15 ELSE (CAST(cat01 AS INTEGER) % 200 - 20) // 10 END AS band,
    value AS population
FROM e_stat.census.census_small_area_age
WHERE LENGTH(area) IN (9, 11)
  AND (cat01 BETWEEN '0220' AND '0360' OR cat01 BETWEEN '0420' AND '0560' OR cat01 IN ('0400', '0600'))
