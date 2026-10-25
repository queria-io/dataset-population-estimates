{# pipelines/sources.py が ipss から取り出した data/e_stat/future_population.parquet。
   5歳階級を町丁の国勢調査に合わせて 16 に束ねる (band 0 = 0〜4歳 … 14 = 70〜74歳、15 = 75歳以上)。 #}
SELECT city_code, year, CAST(sex_code AS VARCHAR) AS sex_code, LEAST(age_from // 5, 15) AS band, SUM(population) AS population
FROM read_parquet('data/e_stat/future_population.parquet')
GROUP BY ALL
