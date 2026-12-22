{# 250m メッシュの人口・年齢 3 区分・世帯総数 (令和2年国勢調査)。人口が 1 人以上のメッシュだけ。 #}
SELECT
    mesh_code,
    SUM(value) FILTER (WHERE item_code = '0010') AS population,
    SUM(value) FILTER (WHERE item_code = '0340') AS households,
    SUM(value) FILTER (WHERE item_code = '0040') AS population_under_15,
    SUM(value) FILTER (WHERE item_code = '0190') AS population_65_over,
    SUM(value) FILTER (WHERE item_code = '0220') AS population_75_over
FROM e_stat.census.population_by_mesh_250m
WHERE item_code IN ('0010', '0340', '0040', '0190', '0220')
GROUP BY mesh_code
HAVING SUM(value) FILTER (WHERE item_code = '0010') > 0
