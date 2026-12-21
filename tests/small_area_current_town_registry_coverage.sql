{# 町丁別の住民基本台帳がある東京都で、どの年も人口の 95% 以上の町丁・字等を住基の町丁と照合できていること。
   名前の正規化 (stg_town_registry_change) が壊れたり、pref_tokyo の表の形が変わったりすると落ちる。 #}

SELECT year, SUM(population_exact) FILTER (WHERE estimation_method = 'town_registry') / SUM(population_exact) AS matched_share
FROM {{ ref('current_population_population_by_small_area') }}
WHERE city_code LIKE '13%'
GROUP BY year
HAVING matched_share IS NULL OR matched_share < 0.95
