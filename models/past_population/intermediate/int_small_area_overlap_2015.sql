{# 2015年と2020年の町丁・字等の図形の、重なる面積。面積は経度・緯度の度で測り、比にだけ使う #}
SELECT
    a.key_code AS key_code_2015,
    b.key_code,
    ST_Area(ST_Intersection(a.geometry, b.geometry)) AS overlap_area,
    ST_Area(a.geometry) AS area_2015,
    ST_Area(b.geometry) AS area_2020
FROM {{ ref('stg_small_area_2015') }} AS a
INNER JOIN {{ ref('stg_small_area_2020') }} AS b ON ST_Intersects(a.geometry, b.geometry)
