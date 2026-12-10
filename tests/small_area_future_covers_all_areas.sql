{# 境界データの町丁・字等が、どれも future_population.population_by_small_area に載っていること。
   市区町村のコードが将来推計人口と合わないと、その市区町村の町丁・字等がまとめて抜ける。 #}
SELECT DISTINCT a.key_code, a.city_code
FROM {{ ref('stg_small_area') }} AS a
WHERE a.key_code NOT IN (SELECT key_code FROM {{ ref('future_population_population_by_small_area') }})
