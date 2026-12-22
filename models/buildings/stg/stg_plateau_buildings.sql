{# PLATEAU の建物を、国勢調査の住宅の建て方に合わせた区分と延床面積の目安を付けて読む。

   building_class:
     detached  住宅・店舗等併用住宅・作業所併用住宅 (国勢調査の一戸建と長屋建に当てる)
     apartment_1_2 / apartment_3_5 / apartment_6_10 / apartment_11_over
               共同住宅・店舗等併用共同住宅を地上階数で分けたもの (国勢調査の共同住宅の階数の区分)
     unknown   用途が不明か無い建物
     other     住宅でない用途の建物

   storey_class は共同住宅の階数の区分を、用途を問わず階数だけで当てたもの。
   storeys は地上階数。無ければ計測高さ ÷ 3 m を丸めた値 (1 階以上)。
   floor_area_m2 は延べ面積があればその値、無ければ外形の面積 × storeys (階数が分からなければ 1 階)。

   buildings_city_codes に市区町村コード (5 桁) を並べると、その市区町村だけを読む (試すとき用)。 #}
{% set city_codes = var('buildings_city_codes', []) %}

WITH raw AS (
    -- 形 (geometry) は面積だけ求めて持ち回らない (メモリを減らす)
    SELECT
        gml_id,
        building_id,
        city_code,
        small_area_code,
        usage,
        usage_code,
        storeys_above_ground,
        total_floor_area_m2,
        latitude,
        longitude,
        source_year,
        year_of_construction,
        COALESCE(storeys_above_ground, GREATEST(ROUND(measured_height_m / 3), 1)::INTEGER) AS storeys,
        -- 建物の外形の面積。経緯度の面積を m² に直す (建物の大きさなら球面の近似で足りる)。
        -- 建築面積の属性は市区町村によって無いか単位が違うので使わない
        ST_Area(geometry) * 111320 * 110574 * COS(RADIANS(latitude)) AS footprint_m2,
        CASE
            WHEN COALESCE(storeys, 1) <= 2 THEN 'apartment_1_2'
            WHEN storeys <= 5 THEN 'apartment_3_5'
            WHEN storeys <= 10 THEN 'apartment_6_10'
            ELSE 'apartment_11_over'
        END AS storey_class
    FROM plateau.buildings.buildings
    WHERE small_area_code IS NOT NULL
{% if city_codes | length > 0 %}
      AND city_code IN ({% for c in city_codes %}'{{ c }}'{% if not loop.last %}, {% endif %}{% endfor %})
{% endif %}
)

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
        WHEN usage_code IN ('412', '414') THEN storey_class
        WHEN usage_code IS NULL OR usage_code = '461' THEN 'unknown'
        ELSE 'other'
    END AS building_class,
    storey_class,
    COALESCE(
        NULLIF(total_floor_area_m2, 0),
        GREATEST(COALESCE(footprint_m2, 0), 0) * GREATEST(COALESCE(storeys, 1), 1)
    ) AS floor_area_m2,
    -- 建築年。0 や 1800 年より前は不明として扱う
    CASE WHEN year_of_construction >= 1800 THEN year_of_construction END AS year_of_construction,
    'plateau' AS source
FROM raw
QUALIFY ROW_NUMBER() OVER (PARTITION BY gml_id ORDER BY source_year DESC) = 1
