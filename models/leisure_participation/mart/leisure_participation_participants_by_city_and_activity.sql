{# 市区町村 × 男女 × 行動の種類の行動者数と行動者率。

   1. 有業の人は、男女 × 年齢階級の行動者率 (全国の有業者) に、職業ごとの行動者率の比を掛けて、市区町村の就業者数に掛ける。
      無業の人と 10〜14歳は、男女 × 年齢階級の行動者率を人口に掛ける
   2. 都道府県 × 男女の公表の行動者率に合計が一致するように、行動の種類ごとに同じ比を掛ける #}
WITH worked AS (
    SELECT city_code, sex_code, age_class_code, SUM(employed_persons) AS employed_persons
    FROM {{ ref('stg_leisure_workers') }}
    GROUP BY ALL
),

-- 国勢調査の人口の表は年齢の分からない人を除くので、就業者数が人口を超えるときは人口までにする
split AS (
    SELECT
        p.*,
        LEAST(1, p.population / NULLIF(e.employed_persons, 0)) AS worker_scale,
        GREATEST(p.population - COALESCE(e.employed_persons, 0), 0) AS not_employed
    FROM {{ ref('stg_leisure_population') }} AS p
    LEFT JOIN worked AS e USING (city_code, sex_code, age_class_code)
),

expected AS (
    SELECT s.prefecture_code, s.city_code, s.sex_code, r.activity_group, r.activity_code, SUM(w.employed_persons * s.worker_scale * r.rate * o.ratio) AS participants
    FROM split AS s
    INNER JOIN {{ ref('stg_leisure_workers') }} AS w USING (city_code, sex_code, age_class_code)
    INNER JOIN {{ ref('stg_leisure_occupation_ratio') }} AS o USING (sex_code, occupation_code)
    INNER JOIN {{ ref('stg_leisure_rate_by_status') }} AS r
        ON r.sex_code = s.sex_code AND r.age_class_code = s.age_class_code AND r.is_employed
        AND r.activity_group = o.activity_group AND r.activity_code = o.activity_code
    GROUP BY ALL
    UNION ALL
    SELECT s.prefecture_code, s.city_code, s.sex_code, r.activity_group, r.activity_code, SUM(s.not_employed * r.rate)
    FROM split AS s
    INNER JOIN {{ ref('stg_leisure_rate_by_status') }} AS r ON r.sex_code = s.sex_code AND r.age_class_code = s.age_class_code AND NOT r.is_employed
    GROUP BY ALL
),

city AS (
    SELECT prefecture_code, city_code, sex_code, activity_group, activity_code, SUM(participants) AS participants
    FROM expected
    GROUP BY ALL
),

population AS (
    SELECT prefecture_code, city_code, sex_code, SUM(population) AS population
    FROM {{ ref('stg_leisure_population') }}
    GROUP BY ALL
),

published AS (
    SELECT SUBSTR(area_code, 1, 2) AS prefecture_code, sex_code, sex, activity_group, activity_code, activity, participation_rate / 100 AS rate
    FROM e_stat.time_use.leisure_participation_by_age_and_area
    WHERE area_level = 'prefecture' AND sex_code IN ('1', '2') AND age_class_code = '0'
),

estimated AS (
    SELECT
        c.city_code,
        c.sex_code,
        b.sex,
        c.activity_group,
        c.activity_code,
        b.activity,
        p.population,
        LEAST(COALESCE(
            c.participants / NULLIF(SUM(c.participants) OVER w, 0) * b.rate * SUM(p.population) OVER w,
            b.rate * p.population
        ), p.population) AS participants
    FROM city AS c
    INNER JOIN population AS p USING (prefecture_code, city_code, sex_code)
    INNER JOIN published AS b USING (prefecture_code, sex_code, activity_group, activity_code)
    WINDOW w AS (PARTITION BY c.prefecture_code, c.sex_code, c.activity_group, c.activity_code)
),

-- 2020年の後に再編された浜松市の区は、いまは無い区の名前を使う
names AS (
    SELECT area_code, prefecture, qualified_name
    FROM e_stat.code.municipality_names
    QUALIFY ROW_NUMBER() OVER (PARTITION BY area_code ORDER BY valid_to DESC NULLS FIRST) = 1
)

SELECT
    e.city_code,
    n.prefecture,
    n.qualified_name AS city_and_county,
    e.sex_code,
    e.sex,
    e.activity_group,
    e.activity_code,
    e.activity,
    ROUND(e.participants)::BIGINT AS participants,
    ROUND(100 * e.participants / e.population, 1) AS participation_rate,
    e.population::BIGINT AS population
FROM estimated AS e
LEFT JOIN names AS n ON n.area_code = e.city_code
WHERE e.population > 0
ORDER BY e.city_code, e.activity_group, e.activity_code, e.sex_code
