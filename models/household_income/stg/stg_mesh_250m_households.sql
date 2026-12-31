{# 250m メッシュの一般世帯数 (令和2年国勢調査)。秘匿・合算のメッシュも公表値のまま使う。 #}
SELECT mesh_code, SUM(value) AS households
FROM e_stat.census.population_by_mesh_250m
WHERE item_code = '0350'
GROUP BY mesh_code
