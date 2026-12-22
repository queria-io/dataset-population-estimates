{# 災害の想定区域のポリゴン (nlftp の hazard)。区域の種類 (hazard_type) ごとに、区分の順位 (class_rank、大きいほど深い・長い・危ない) を付ける。
   同じ場所に重なる区域 (河川ごとの洪水、警戒区域と特別警戒区域) は、後で地点ごとに最も大きい順位を 1 つ取る。

   flood             洪水浸水想定区域 (想定最大規模)。浸水深ランク 1→1、2→2、3→3、4〜6→4
   flood_duration    浸水継続時間。ランク 1 (12 時間未満)→1、2 (12〜24 時間)→2、3 (24〜72 時間)→3、4 以上 (72 時間以上)→4
   flood_overflow    家屋倒壊等氾濫想定区域 (氾濫流)
   flood_bank_erosion 家屋倒壊等氾濫想定区域 (河岸侵食)
   tsunami           津波浸水想定。浸水深の区分の下限で 0.5m 未満→1、0.5〜3m→2、3〜5m→3、5m 以上→4
   storm_surge       高潮浸水想定区域。津波と同じ
   landslide         土砂災害警戒区域 (指定済み)。警戒区域→1、特別警戒区域→2

   xmin〜ymax はポリゴンの外接矩形。点と突き合わせる前の絞り込みに使う。 #}

{% set water_rank %}
CASE
    WHEN COALESCE(depth_min_m, 0) < 0.5 THEN 1
    WHEN depth_min_m < 3 THEN 2
    WHEN depth_min_m < 5 THEN 3
    ELSE 4
END
{% endset %}

WITH zones AS (
    SELECT 'flood' AS hazard_type, LEAST(depth_rank, 4) AS class_rank, geometry, xmin, ymin, xmax, ymax
    FROM nlftp.hazard.flood_inundation_areas

    UNION ALL
    SELECT 'flood_duration', LEAST(duration_rank, 4), geometry, NULL, NULL, NULL, NULL
    FROM nlftp.hazard.flood_duration_areas

    UNION ALL
    SELECT CASE hazard_class WHEN 1 THEN 'flood_overflow' ELSE 'flood_bank_erosion' END, 1, geometry, NULL, NULL, NULL, NULL
    FROM nlftp.hazard.flood_collapse_areas

    UNION ALL
    SELECT 'tsunami', {{ water_rank }}, geometry, NULL, NULL, NULL, NULL
    FROM nlftp.hazard.tsunami_inundation_areas

    UNION ALL
    SELECT 'storm_surge', {{ water_rank }}, geometry, NULL, NULL, NULL, NULL
    FROM nlftp.hazard.storm_surge_inundation_areas

    UNION ALL
    SELECT 'landslide', CASE WHEN zone_type = '土砂災害特別警戒区域' THEN 2 ELSE 1 END, geometry, NULL, NULL, NULL, NULL
    FROM nlftp.hazard.landslide_hazard_areas
    WHERE is_designated
)

SELECT
    hazard_type,
    class_rank,
    geometry,
    COALESCE(xmin, ST_XMin(geometry)) AS xmin,
    COALESCE(ymin, ST_YMin(geometry)) AS ymin,
    COALESCE(xmax, ST_XMax(geometry)) AS xmax,
    COALESCE(ymax, ST_YMax(geometry)) AS ymax
FROM zones
WHERE geometry IS NOT NULL
