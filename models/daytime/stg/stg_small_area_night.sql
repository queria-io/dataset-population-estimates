{# 町丁・字等 × 男女 × 年齢階級の夜間人口 (令和2年国勢調査)。e_stat から読む。
   age_band は昼間人口の表の年齢階級と同じ符号: 01 = 15歳未満、02 = 15〜19歳 から5歳ごと、13 = 70〜74歳、14 = 75歳以上。 #}
SELECT
    area_code AS key_code,
    CASE WHEN item_code < '0410' THEN '1' ELSE '2' END AS sex_code,
    CASE
        WHEN item_code IN ('0370', '0570') THEN '01'
        WHEN item_code IN ('0400', '0600') THEN '14'
        ELSE LPAD(((CAST(item_code AS INTEGER) % 200 - 20) // 10 - 1)::VARCHAR, 2, '0')
    END AS age_band,
    value AS population
FROM e_stat.census.population_by_age_and_small_area
WHERE LENGTH(area_code) IN (9, 11)
  AND (item_code BETWEEN '0250' AND '0360' OR item_code BETWEEN '0450' AND '0560' OR item_code IN ('0370', '0400', '0570', '0600'))
