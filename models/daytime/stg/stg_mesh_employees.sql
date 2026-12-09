{# 1km メッシュの事業所数・従業者数 (平成28年経済センサス、A～R 全産業)。e_stat から読む。 #}
SELECT
    mesh_code,
    SUM(CASE WHEN item_code = '0200' THEN value END) AS employees,
    SUM(CASE WHEN item_code = '0010' THEN value END) AS establishments
FROM e_stat.economic_census.establishments_by_industry_and_mesh_1km
WHERE item_code IN ('0010', '0200')
GROUP BY mesh_code
