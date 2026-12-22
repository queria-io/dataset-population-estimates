{# 建物 × 区域の種類ごとに、建物の代表点が入る区域の最も大きい区分の順位。どの区域にも入らない建物は行が無い。
   建物は、建物ごとの推計で人が配られた建物 (int_buildings と int_building_population)。

   hazard_areas_city_codes に市区町村コード (5 桁) を並べると、その市区町村の建物だけにする (試すとき用)。

   全国の区域 (洪水だけで 2,500 万ポリゴン) と建物を直接重ねると重いので、緯度 30 秒 × 経度 45 秒 (3 次メッシュの大きさ) の
   升目の番号で先に結び、同じ升目の組だけ ST_Intersects で確かめる。区域は外接矩形が掛かるすべての升目に入れる。 #}

{% set city_codes = var('hazard_areas_city_codes', []) %}

WITH points AS (
    SELECT
        b.gml_id,
        b.longitude,
        b.latitude,
        FLOOR(b.latitude * 120)::INT AS cell_y,
        FLOOR(b.longitude * 80)::INT AS cell_x
    FROM {{ ref('int_buildings') }} AS b
    INNER JOIN {{ ref('int_building_population') }} AS p USING (gml_id, key_code)
    WHERE p.population > 0
{% if city_codes | length > 0 %}
      AND b.city_code IN ({% for c in city_codes %}'{{ c }}'{% if not loop.last %}, {% endif %}{% endfor %})
{% endif %}
),

zone_rows AS (
    SELECT
        hazard_type,
        class_rank,
        geometry,
        xmin,
        xmax,
        UNNEST(range(FLOOR(ymin * 120)::INT, FLOOR(ymax * 120)::INT + 1)) AS cell_y
    FROM {{ ref('stg_hazard_zones') }}
),

zone_cells AS (
    SELECT
        hazard_type,
        class_rank,
        geometry,
        cell_y,
        UNNEST(range(FLOOR(xmin * 80)::INT, FLOOR(xmax * 80)::INT + 1)) AS cell_x
    FROM zone_rows
)

SELECT
    p.gml_id,
    z.hazard_type,
    MAX(z.class_rank) AS class_rank
FROM points AS p
INNER JOIN zone_cells AS z USING (cell_y, cell_x)
WHERE ST_Intersects(z.geometry, ST_Point(p.longitude, p.latitude))
GROUP BY p.gml_id, z.hazard_type
