{# 2020年国勢調査の町丁・字等。飛び地や島の図形は 1 つにまとめる #}
WITH shapes AS (
    SELECT key_code, ST_Union_Agg(ST_MakeValid(geometry)) AS geometry
    FROM e_stat.boundary.small_area_boundary_parts
    GROUP BY key_code
)

SELECT
    a.key_code,
    a.prefecture_code,
    a.prefecture_code || a.city_code AS city_code,
    a.prefecture,
    a.city_and_county,
    a.area_name,
    a.population,
    a.households,
    s.geometry
FROM e_stat.boundary.small_area_boundaries AS a
INNER JOIN shapes AS s ON s.key_code = a.key_code
