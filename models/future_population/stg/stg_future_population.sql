{# 市区町村の男女・5歳階級別の将来推計人口 2020〜2050年 (社人研 令和5年推計)。ipss から読む。
   5歳階級を町丁の国勢調査に合わせて 16 に束ねる (band 0 = 0〜4歳 … 14 = 70〜74歳、15 = 75歳以上)。 #}
SELECT city_code, year, CAST(sex_code AS VARCHAR) AS sex_code, LEAST(age_from // 5, 15) AS band, SUM(population) AS population
FROM ipss.regional_projection.population_by_city
WHERE area_level <> 'prefecture'
GROUP BY ALL
