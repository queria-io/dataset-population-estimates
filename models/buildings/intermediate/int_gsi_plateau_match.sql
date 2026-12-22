{# 地理院の建物 (stg_gsi_located) のうち、代表点が PLATEAU の建物の外形に入るものと、その PLATEAU の建物。
   PLATEAU のある市区町村の建物だけを調べる。int_gsi_buildings で PLATEAU と重なる建物を除くのと、
   int_gsi_residential_weight で地理院の建物の住宅らしさを PLATEAU の用途から求めるのに使う。
   重い空間結合を段に分けるため、hidden のテーブルにする。 #}
{% set city_codes = var('buildings_city_codes', []) %}

WITH plateau AS (
    SELECT gml_id, city_code, geometry
    FROM plateau.buildings.buildings
{% if city_codes | length > 0 %}
    WHERE city_code IN ({% for c in city_codes %}'{{ c }}'{% if not loop.last %}, {% endif %}{% endfor %})
{% endif %}
)

SELECT l.tile_x, l.tile_y, l.feature_index, p.gml_id
FROM {{ ref('stg_gsi_located') }} AS l
INNER JOIN plateau AS p ON ST_Intersects(p.geometry, l.point)
WHERE LEFT(l.key_code, 5) IN (SELECT DISTINCT city_code FROM plateau)
