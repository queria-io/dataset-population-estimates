{# 想定区域と突き合わせる建物の代表点。建物ごとの推計で人が配られた建物 (int_buildings と int_building_population) だけ。
   cell_y・cell_x は緯度 7.5 秒 × 経度 11.25 秒 (3 次メッシュの 1/4) の升目の番号 (int_hazard_point_zones で使う)。

   hazard_areas_city_codes に市区町村コード (5 桁) を並べると、その市区町村の建物だけにする (試すとき用)。 #}

{% set city_codes = var('hazard_areas_city_codes', []) %}

SELECT
    b.gml_id,
    b.longitude,
    b.latitude,
    FLOOR(b.latitude * 480)::INT AS cell_y,
    FLOOR(b.longitude * 320)::INT AS cell_x
FROM {{ ref('int_buildings') }} AS b
INNER JOIN {{ ref('int_building_population') }} AS p USING (gml_id, key_code)
WHERE p.year = {{ var('buildings_reference_year') }}
  AND p.population > 0
{% if city_codes | length > 0 %}
  AND b.city_code IN ({% for c in city_codes %}'{{ c }}'{% if not loop.last %}, {% endif %}{% endfor %})
{% endif %}
