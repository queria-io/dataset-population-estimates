{# 町丁・字等のポリゴンと人口 (9 桁の字と 11 桁の丁目)。e_stat の境界データから読む。 #}
SELECT
    key_code,
    prefecture_code || city_code AS city_code,
    prefecture_name AS prefecture,
    city_name AS city_and_county,
    area_name,
    jinko,
    geometry
FROM e_stat.boundary.small_area
WHERE LENGTH(key_code) IN (9, 11)
