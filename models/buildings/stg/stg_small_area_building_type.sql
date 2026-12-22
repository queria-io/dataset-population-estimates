{# 町丁・字等の住宅の建て方別の主世帯数 (令和2年国勢調査)。一戸建と長屋建はまとめて detached にする。 #}
SELECT
    area_code AS key_code,
    CASE item_code
        WHEN '0020' THEN 'detached'
        WHEN '0030' THEN 'detached'
        WHEN '0050' THEN 'apartment_1_2'
        WHEN '0060' THEN 'apartment_3_5'
        WHEN '0070' THEN 'apartment_6_10'
        WHEN '0080' THEN 'apartment_11_over'
    END AS building_class,
    SUM(value) AS households
FROM e_stat.census.households_by_building_type_and_small_area
WHERE item_code IN ('0020', '0030', '0050', '0060', '0070', '0080')
  AND LENGTH(area_code) IN (9, 11)
GROUP BY ALL
