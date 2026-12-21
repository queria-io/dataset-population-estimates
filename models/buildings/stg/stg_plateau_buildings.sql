{# PLATEAU の建物を、国勢調査の住宅の建て方に合わせた区分と延床面積の目安を付けて読む。

   building_class:
     detached  住宅・店舗等併用住宅・作業所併用住宅 (国勢調査の一戸建と長屋建に当てる)
     apartment_1_2 / apartment_3_5 / apartment_6_10 / apartment_11_over
               共同住宅・店舗等併用共同住宅を地上階数で分けたもの (国勢調査の共同住宅の階数の区分)
     unknown   用途が不明か無い建物
     other     住宅でない用途の建物

   floor_area_m2 は延べ面積があればその値、無ければ建築面積 × 地上階数 (階数が無ければ 1 階)。

   buildings_city_codes に市区町村コード (5 桁) を並べると、その市区町村だけを読む (試すとき用)。 #}
{% set city_codes = var('buildings_city_codes', []) %}

SELECT
    gml_id,
    building_id,
    city_code,
    small_area_code AS key_code,
    usage,
    storeys_above_ground,
    latitude,
    longitude,
    CASE
        WHEN usage_code IN ('411', '413', '415') THEN 'detached'
        WHEN usage_code IN ('412', '414') THEN
            CASE
                WHEN COALESCE(storeys_above_ground, 1) <= 2 THEN 'apartment_1_2'
                WHEN storeys_above_ground <= 5 THEN 'apartment_3_5'
                WHEN storeys_above_ground <= 10 THEN 'apartment_6_10'
                ELSE 'apartment_11_over'
            END
        WHEN usage_code IS NULL OR usage_code = '461' THEN 'unknown'
        ELSE 'other'
    END AS building_class,
    COALESCE(
        NULLIF(total_floor_area_m2, 0),
        GREATEST(footprint_area_m2, 0) * GREATEST(COALESCE(storeys_above_ground, 1), 1)
    ) AS floor_area_m2
FROM plateau.buildings.buildings
WHERE small_area_code IS NOT NULL
{% if city_codes | length > 0 %}
  AND city_code IN ({% for c in city_codes %}'{{ c }}'{% if not loop.last %}, {% endif %}{% endfor %})
{% endif %}
QUALIFY ROW_NUMBER() OVER (PARTITION BY gml_id ORDER BY source_year DESC) = 1
