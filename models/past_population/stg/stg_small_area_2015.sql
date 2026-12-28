{# 2015年国勢調査の町丁・字等。飛び地や島の図形は 1 つにまとめる。人口と世帯数は代表の図形の行にだけ入っている #}
SELECT
    key_code,
    ANY_VALUE(prefecture_code) AS prefecture_code,
    CAST(SUM(population) AS BIGINT) AS population,
    CAST(SUM(households) AS BIGINT) AS households,
    ST_Union_Agg(ST_MakeValid(geometry)) AS geometry
FROM e_stat.boundary.small_area_boundary_parts_2015
GROUP BY key_code
