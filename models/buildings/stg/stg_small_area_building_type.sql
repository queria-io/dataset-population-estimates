{# 町丁・字等の住宅の建て方別の主世帯数 (令和2年・令和7年国勢調査)。一戸建と長屋建はまとめて detached にする。
   area_code はその年の町丁・字等のコード。令和2年の境界へは stg_small_area_crosswalk で移す。
   令和7年の秘匿の値 (NULL) は 0 にする (値は合算先に入っている)。 #}
{% for year, table in [(2020, 'households_by_building_type_and_small_area'), (2025, 'households_by_building_type_and_small_area_2025')] %}
SELECT
    {{ year }} AS year,
    area_code,
    CASE item_code
        WHEN '0020' THEN 'detached'
        WHEN '0030' THEN 'detached'
        WHEN '0050' THEN 'apartment_1_2'
        WHEN '0060' THEN 'apartment_3_5'
        WHEN '0070' THEN 'apartment_6_10'
        WHEN '0080' THEN 'apartment_11_over'
    END AS building_class,
    SUM(COALESCE(value, 0)) AS households
FROM e_stat.census.{{ table }}
WHERE item_code IN ('0020', '0030', '0050', '0060', '0070', '0080')
  AND LENGTH(area_code) IN (9, 11)
GROUP BY ALL
{% if not loop.last %}UNION ALL{% endif %}
{% endfor %}
