{# 町丁・字等別の昼間人口。市区町村の公表値を町丁・字等へ按分して作る。

   population_by_mesh_1km と同じく、昼間人口を「その場に残る人」と「そこで働く・学ぶ人」に分けて配る。
   違うのはウェイトの取り方だけ。

     その場に残る人     → 町丁・字等の夜間人口 (国勢調査の小地域集計) で按分
     そこで働く・学ぶ人 → 町丁・字等の従業者数の推計で按分

   従業者数は町丁・字等では公表されていないので、1km メッシュの従業者数を、メッシュと
   町丁・字等が重なる面積の割合で配って作る。メッシュの中で事業所が一様に散らばっていると
   仮定するので、工場や大学のように一か所に集まる所は周りへ均される。

   ウェイトは市区町村の中で正規化するので、市区町村ごとに合計すると公表昼間人口 (A6107) に
   一致する。メッシュの値を町丁へ面積で落とすやり方と違い、市境のメッシュから隣の市の人が
   混ざらないので、後から補正しなくてよい。 #}

WITH area AS (
    -- 元のポリゴンは1つの町丁・字等が複数の行に分かれることがある (飛び地)。
    -- 分かれた行の人口は先頭の行にだけ入り、残りは 0 なので、足せば町丁・字等の値になる
    SELECT
        key_code,
        ANY_VALUE(city_code) AS city_code,
        ANY_VALUE(prefecture) AS prefecture,
        ANY_VALUE(city_and_county) AS city_and_county,
        ANY_VALUE(area_name) AS area_name,
        SUM(population) AS nighttime_population,
        ST_Union_Agg(geometry) AS geometry
    FROM {{ ref('stg_small_area') }}
    GROUP BY key_code
),

mesh AS (
    SELECT e.mesh_code, e.employees, b.geometry
    FROM {{ ref('stg_mesh_employees') }} AS e
    INNER JOIN {{ ref('stg_mesh_1km') }} AS b ON e.mesh_code = b.mesh_code
    WHERE e.employees > 0
),

employees AS (
    SELECT
        a.key_code,
        SUM(m.employees * ST_Area(ST_Intersection(a.geometry, m.geometry)) / ST_Area(m.geometry)) AS employees
    FROM area AS a
    INNER JOIN mesh AS m ON ST_Intersects(a.geometry, m.geometry)
    GROUP BY a.key_code
),

weighted AS (
    SELECT
        a.*,
        COALESCE(e.employees, 0) AS employees,
        SUM(a.nighttime_population) OVER (PARTITION BY a.city_code) AS city_night_sum,
        SUM(COALESCE(e.employees, 0)) OVER (PARTITION BY a.city_code) AS city_employee_sum
    FROM area AS a
    LEFT JOIN employees AS e ON a.key_code = e.key_code
),

estimated AS (
    SELECT
        w.*,
        CASE
            WHEN c.city_code IS NULL THEN w.nighttime_population
            ELSE
                COALESCE(c.staying * w.nighttime_population / NULLIF(w.city_night_sum, 0), 0)
                + CASE
                    WHEN w.city_employee_sum > 0 THEN c.commuting_in * w.employees / w.city_employee_sum
                    ELSE COALESCE(c.commuting_in * w.nighttime_population / NULLIF(w.city_night_sum, 0), 0)
                END
        END AS daytime_population
    FROM weighted AS w
    LEFT JOIN {{ ref('municipal_daytime_control') }} AS c ON w.city_code = c.city_code
)

SELECT
    key_code,
    city_code,
    prefecture,
    city_and_county,
    area_name,
    CAST(nighttime_population AS BIGINT) AS nighttime_population,
    CAST(ROUND(daytime_population) AS BIGINT) AS daytime_population,
    CASE
        WHEN nighttime_population > 0 THEN ROUND(daytime_population * 100.0 / nighttime_population, 1)
    END AS daytime_ratio,
    CAST(ROUND(daytime_population) AS BIGINT) - CAST(nighttime_population AS BIGINT) AS daytime_night_diff,
    ROUND(employees, 1) AS employees,
    daytime_population AS daytime_population_exact,
    geometry
FROM estimated
ORDER BY key_code
