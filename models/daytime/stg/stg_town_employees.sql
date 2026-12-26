{# 町丁・大字 × 産業大分類の従業者数 (令和3年経済センサス‐活動調査、公務を含む)。e_stat から読む。AS は全産業、AB は農林漁業。 #}
SELECT area_code, city_code, town_name, industry_code, employees
FROM e_stat.economic_census.establishments_by_industry_and_small_area
WHERE organization_code = '0' AND area_level = 'small_area' AND employees > 0
