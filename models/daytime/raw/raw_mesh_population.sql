{# pipelines/sources.py が e_stat から取り出した data/e_stat/mesh_population.parquet。 #}
SELECT * FROM read_parquet('data/e_stat/mesh_population.parquet')
