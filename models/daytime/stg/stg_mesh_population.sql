{# 1km メッシュの夜間人口 (令和2年国勢調査の人口総数)。e_stat から読む。 #}
SELECT mesh_code, SUM(value) AS nighttime_population
FROM e_stat.census.population_by_mesh_1km
WHERE item_code = '0010'
GROUP BY mesh_code
