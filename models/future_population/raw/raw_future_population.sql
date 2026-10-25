{# pipelines/sources.py が nlftp から取り出した data/e_stat/future_population.parquet を、年ごとの縦持ちにする。 #}
SELECT city_code, CAST(RIGHT(name, 4) AS INTEGER) AS year, population
FROM (
    UNPIVOT (SELECT * FROM read_parquet('data/e_stat/future_population.parquet'))
    ON COLUMNS('^population_\d{4}$')
    INTO NAME name VALUE population
)
