{# 町丁・字等の住宅の所有の関係別一般世帯数と秘匿・合算区分 cat02 (令和2年国勢調査)。e_stat から読む。 #}
SELECT area AS key_code, cat01, cat02, value
FROM e_stat.census.census_small_area_housing
WHERE cat01 IN ('0010', '0020', '0030')
  AND LENGTH(area) IN (9, 11)
