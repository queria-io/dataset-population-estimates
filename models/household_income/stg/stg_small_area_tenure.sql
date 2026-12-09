{# 町丁・字等の住宅の所有の関係別一般世帯数と秘匿・合算区分 cat02 (令和2年国勢調査)。e_stat から読む。 #}
SELECT area_code AS key_code, item_code, cat02, value
FROM e_stat.census.households_by_tenure_and_small_area
WHERE item_code IN ('0010', '0020', '0030')
  AND LENGTH(area_code) IN (9, 11)
