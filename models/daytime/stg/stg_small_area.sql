{# 町丁・字等のポリゴンと人口 (9 桁の字と 11 桁の丁目)。e_stat の境界データから読む。 #}
SELECT
    key_code,
    prefecture_code || city_code AS city_code,
    prefecture,
    city_and_county,
    area_name,
    population,
    geometry
FROM e_stat.boundary.small_area_boundaries
WHERE LENGTH(key_code) IN (9, 11)
