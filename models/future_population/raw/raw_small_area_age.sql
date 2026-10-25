{# pipelines/sources.py が e_stat から取り出した data/e_stat/small_area_age.parquet。
   cat01 を男女 (1 男 / 2 女) と band (0 = 0〜4歳 … 14 = 70〜74歳、15 = 75歳以上) に読み替える。 #}
SELECT
    key_code,
    CASE WHEN cat01 < '0410' THEN '1' ELSE '2' END AS sex_code,
    CASE WHEN cat01 IN ('0400', '0600') THEN 15 ELSE (CAST(cat01 AS INTEGER) % 200 - 20) // 10 END AS band,
    value AS population
FROM read_parquet('data/e_stat/small_area_age.parquet')
