{# 町丁・字等 × 建物の区分 (building_group) ごとの、男女・5 歳階級の人口の割合。
   buildings_population_by_building の population_exact に掛けると、建物ごとの男女・5 歳階級別人口になる。 #}
SELECT
    year,
    key_code,
    LEFT(key_code, 5) AS city_code,
    building_group,
    sex_code,
    CASE sex_code WHEN '1' THEN '男' ELSE '女' END AS sex,
    CASE WHEN band = 15 THEN '75歳~' ELSE band * 5 || '~' || band * 5 + 4 || '歳' END AS age_class,
    band * 5 AS age_from,
    CASE WHEN band < 15 THEN band * 5 + 4 END AS age_to,
    share
FROM {{ ref('int_building_age_share') }}
ORDER BY year, key_code, building_group, sex_code, age_from
