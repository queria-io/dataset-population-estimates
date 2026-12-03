{# 1km メッシュの事業所数・従業者数 (平成28年経済センサス、A～R 全産業)。e_stat から読む。 #}
SELECT
    mesh_code,
    SUM(CASE WHEN cat01 = '0200' THEN value END) AS employees,
    SUM(CASE WHEN cat01 = '0010' THEN value END) AS establishments
FROM e_stat.economic_census.establishment_mesh_1km
WHERE cat01 IN ('0010', '0200')
GROUP BY mesh_code
