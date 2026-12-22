{# 250m メッシュの人口 (令和2年国勢調査)。秘匿・合算のメッシュも公表値のまま使う。 #}
SELECT
    mesh_code,
    SUM(value) AS population
FROM e_stat.census.population_by_mesh_250m
WHERE item_code = '0010'
GROUP BY mesh_code
