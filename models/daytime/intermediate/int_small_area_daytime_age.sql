{# 町丁・字等 × 男女 × 年齢 5 区分の昼間人口 (丸める前)。市区町村の公表値を 3 つに分けて配る。

     そこで働く人     → 産業大分類ごとに、町丁・字等の従業者数で按分
     通学する人       → 15歳未満は町丁・字等の15歳未満の夜間人口、15歳以上は教育,学習支援業 (O) の従業者数で按分
     それ以外の人     → 町丁・字等の男女・年齢階級別の夜間人口で按分

   産業の従業者がいない市区町村では、全産業の従業者数、夜間人口の総数の順に代わりに使う。
   年齢の分からない人は、市区町村 × 男女ごとに、年齢の分かる人の構成で分ける。
   staying は population のうち、15歳未満と「それ以外の人」(夜間人口で按分した分)。 #}
WITH night AS (
    SELECT
        a.key_code,
        a.city_code,
        n.sex_code,
        n.age_band,
        {{ daytime_age_class('n.age_band') }} AS age_class_code,
        n.population,
        SUM(n.population) OVER (PARTITION BY a.city_code, n.sex_code, n.age_band) AS city_population
    FROM {{ ref('int_small_area_mesh_employees') }} AS a
    INNER JOIN {{ ref('stg_small_area_night') }} AS n ON n.key_code = a.key_code
),

city AS (
    SELECT *, population - workers - students AS others, {{ daytime_age_class('age_band') }} AS age_class_code
    FROM {{ ref('stg_city_daytime') }}
    WHERE age_band IS NOT NULL
),

-- 市区町村の中で 1 になる割合。industry_code の N は夜間人口の総数
share AS (
    SELECT key_code, city_code, industry_code, employees / SUM(employees) OVER (PARTITION BY city_code, industry_code) AS share
    FROM {{ ref('int_small_area_employees') }}
    UNION ALL
    SELECT key_code, city_code, 'N', nighttime_population / SUM(nighttime_population) OVER (PARTITION BY city_code)
    FROM {{ ref('int_small_area_mesh_employees') }}
    QUALIFY SUM(nighttime_population) OVER (PARTITION BY city_code) > 0
),

available AS (
    SELECT DISTINCT city_code, industry_code FROM share
),

-- 割合で配る人数: 働く人は産業ごと、15歳以上の通学する人は O
commuters AS (
    SELECT city_code, sex_code, age_class_code, industry_code, workers AS persons FROM {{ ref('stg_city_workers') }}
    UNION ALL
    SELECT city_code, sex_code, age_class_code, 'O', SUM(students) FROM city WHERE age_band <> '01' GROUP BY ALL
    UNION ALL
    -- その年齢階級の夜間人口が市区町村に無いときは、夜間人口の総数で配る
    SELECT c.city_code, c.sex_code, c.age_class_code, 'N', SUM(CASE WHEN c.age_band = '01' THEN c.others + c.students ELSE c.others END)
    FROM city AS c
    WHERE NOT EXISTS (SELECT 1 FROM night AS n WHERE n.city_code = c.city_code AND n.sex_code = c.sex_code AND n.age_band = c.age_band AND n.population > 0)
    GROUP BY ALL
),

routed AS (
    SELECT
        c.city_code,
        c.sex_code,
        c.age_class_code,
        CASE
            WHEN (c.city_code, c.industry_code) IN (SELECT (city_code, industry_code) FROM available) THEN c.industry_code
            WHEN (c.city_code, 'AS') IN (SELECT (city_code, industry_code) FROM available) THEN 'AS'
            ELSE 'N'
        END AS industry_code,
        SUM(c.persons) AS persons
    FROM commuters AS c
    WHERE c.persons > 0
    GROUP BY ALL
),

allocated AS (
    SELECT s.key_code, r.city_code, r.sex_code, r.age_class_code, SUM(r.persons * s.share) AS population, FALSE AS is_staying
    FROM routed AS r
    INNER JOIN share AS s ON s.city_code = r.city_code AND s.industry_code = r.industry_code
    GROUP BY ALL
    UNION ALL
    SELECT
        n.key_code,
        n.city_code,
        n.sex_code,
        n.age_class_code,
        SUM((c.others + CASE WHEN c.age_band = '01' THEN c.students ELSE 0 END) * n.population / n.city_population) AS population,
        TRUE
    FROM night AS n
    INNER JOIN city AS c ON c.city_code = n.city_code AND c.sex_code = n.sex_code AND c.age_band = n.age_band
    WHERE n.population > 0
    GROUP BY ALL
),

known AS (
    SELECT key_code, city_code, sex_code, age_class_code, SUM(population) AS population, COALESCE(SUM(population) FILTER (is_staying), 0) AS staying
    FROM allocated
    GROUP BY ALL
),

total AS (
    SELECT city_code, sex_code, SUM(population) AS population
    FROM {{ ref('stg_city_daytime') }}
    GROUP BY ALL
)

SELECT
    k.key_code,
    k.city_code,
    k.sex_code,
    k.age_class_code,
    k.population * t.population / SUM(k.population) OVER (PARTITION BY k.city_code, k.sex_code) AS population,
    k.staying * t.population / SUM(k.population) OVER (PARTITION BY k.city_code, k.sex_code) AS staying
FROM known AS k
INNER JOIN total AS t USING (city_code, sex_code)
