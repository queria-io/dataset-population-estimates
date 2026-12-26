{# 距離を測る建物の代表点。建物ごとの推計で人が配られた建物 (int_buildings と int_building_population) だけ。
   prefecture_code は建物が入る町丁・字等の都道府県 (key_code の先頭 2 桁)。

   facility_distance_prefecture_codes に都道府県コード (2 桁) を並べると、その都道府県の建物だけにする (試すとき用)。 #}

{% set prefecture_codes = var('facility_distance_prefecture_codes', []) %}

SELECT
    b.gml_id,
    b.key_code,
    LEFT(b.key_code, 2) AS prefecture_code,
    b.latitude,
    b.longitude
FROM {{ ref('int_buildings') }} AS b
INNER JOIN {{ ref('int_building_population') }} AS p USING (gml_id, key_code)
WHERE p.year = {{ var('buildings_reference_year') }}
  AND p.population > 0
{% if prefecture_codes | length > 0 %}
  AND LEFT(b.key_code, 2) IN ({% for c in prefecture_codes %}'{{ c }}'{% if not loop.last %}, {% endif %}{% endfor %})
{% endif %}
