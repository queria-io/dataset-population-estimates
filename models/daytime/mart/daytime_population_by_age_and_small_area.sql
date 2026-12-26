{# 町丁・字等 × 男女 × 年齢 5 区分の昼間人口と夜間人口。作り方は int_small_area_daytime_age。 #}
WITH age_class(age_class_code, age_class, age_from, age_to) AS (
    VALUES ('1', '15歳未満', 0, 14), ('2', '15～24歳', 15, 24), ('3', '25～44歳', 25, 44), ('4', '45～64歳', 45, 64), ('5', '65歳以上', 65, NULL)
),

night AS (
    SELECT key_code, sex_code, {{ daytime_age_class('age_band') }} AS age_class_code, SUM(population) AS population
    FROM {{ ref('stg_small_area_night') }}
    GROUP BY ALL
)

SELECT
    a.key_code,
    a.city_code,
    a.prefecture,
    a.city_and_county,
    a.area_name,
    s.sex_code,
    s.sex,
    g.age_class_code,
    g.age_class,
    g.age_from,
    g.age_to,
    COALESCE(n.population, 0)::BIGINT AS nighttime_population,
    ROUND(COALESCE(d.population, 0))::BIGINT AS daytime_population
FROM {{ ref('int_small_area_mesh_employees') }} AS a
CROSS JOIN (VALUES ('1', '男'), ('2', '女')) AS s(sex_code, sex)
CROSS JOIN age_class AS g
LEFT JOIN night AS n ON n.key_code = a.key_code AND n.sex_code = s.sex_code AND n.age_class_code = g.age_class_code
LEFT JOIN {{ ref('int_small_area_daytime_age') }} AS d ON d.key_code = a.key_code AND d.sex_code = s.sex_code AND d.age_class_code = g.age_class_code
ORDER BY a.key_code, s.sex_code, g.age_class_code
