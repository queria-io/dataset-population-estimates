{# 区域の種類 × 区分の順位の名前。class は出力の区分のコード。 #}
SELECT * FROM (VALUES
    ('flood', 1, 'depth_0m'),
    ('flood', 2, 'depth_0_5m'),
    ('flood', 3, 'depth_3m'),
    ('flood', 4, 'depth_5m'),
    ('tsunami', 1, 'depth_0m'),
    ('tsunami', 2, 'depth_0_5m'),
    ('tsunami', 3, 'depth_3m'),
    ('tsunami', 4, 'depth_5m'),
    ('storm_surge', 1, 'depth_0m'),
    ('storm_surge', 2, 'depth_0_5m'),
    ('storm_surge', 3, 'depth_3m'),
    ('storm_surge', 4, 'depth_5m'),
    ('flood_duration', 1, 'duration_0h'),
    ('flood_duration', 2, 'duration_12h'),
    ('flood_duration', 3, 'duration_24h'),
    ('flood_duration', 4, 'duration_72h'),
    ('flood_overflow', 1, 'inside'),
    ('flood_bank_erosion', 1, 'inside'),
    ('landslide', 1, 'warning'),
    ('landslide', 2, 'special_warning')
) AS t (hazard_type, class_rank, class)
