{# 町丁・字等別の、1km メッシュから見込んだ従業者数と夜間人口。
   メッシュの従業者数を、メッシュと町丁・字等が重なる面積の割合で配る。町丁・大字別の従業者数 (int_small_area_employees) を
   複数の町丁・字等に分けるときの重みと、名前を照合できない所の値に使う。 #}
WITH area AS (
    -- 元のポリゴンは1つの町丁・字等が複数の行に分かれることがある (飛び地)。
    -- 分かれた行の人口は先頭の行にだけ入り、残りは 0 なので、足せば町丁・字等の値になる
    SELECT
        key_code,
        ANY_VALUE(city_code) AS city_code,
        ANY_VALUE(prefecture) AS prefecture,
        ANY_VALUE(city_and_county) AS city_and_county,
        ANY_VALUE(area_name) AS area_name,
        CAST(SUM(population) AS BIGINT) AS nighttime_population,
        ST_Union_Agg(geometry) AS geometry
    FROM {{ ref('stg_small_area') }}
    GROUP BY key_code
),

mesh AS (
    SELECT e.mesh_code, e.employees, b.geometry
    FROM {{ ref('stg_mesh_employees') }} AS e
    INNER JOIN {{ ref('stg_mesh_1km') }} AS b ON e.mesh_code = b.mesh_code
    WHERE e.employees > 0
),

employees AS (
    SELECT
        a.key_code,
        SUM(m.employees * ST_Area(ST_Intersection(a.geometry, m.geometry)) / ST_Area(m.geometry)) AS employees
    FROM area AS a
    INNER JOIN mesh AS m ON ST_Intersects(a.geometry, m.geometry)
    GROUP BY a.key_code
)

SELECT a.*, COALESCE(e.employees, 0) AS mesh_employees
FROM area AS a
LEFT JOIN employees AS e ON a.key_code = e.key_code
