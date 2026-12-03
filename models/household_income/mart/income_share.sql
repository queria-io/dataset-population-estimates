{# 地域・所有の関係ごとの、年収階級別の世帯の割合。町丁・字等へ配るときの分布になる。

   所有の関係は国勢調査の小地域集計で取れる3つにまとめる。
     owned          持ち家
     private_rented 民営借家
     other_rented   公営の借家・UR・公社の借家・給与住宅

   地域は住宅・土地統計調査に行がある市区町村 (政令指定都市は区も) と都道府県。
   市区町村の行は全市と人口の多い町村だけなので、載らない町村のために、都道府県から
   載っている市区町村を引いた残り (remainder) も作る。標本からの推定値どうしの引き算なので、
   負になるセルは 0 にする。

   年収階級に「不詳」は無いので、割合の分母は10区分の合計にする。不詳の世帯は
   年収の分かる世帯と同じ分布だと仮定することになる。 #}
WITH src AS (
    SELECT
        area,
        area_level,
        CASE tenure_code
            WHEN '1' THEN 'owned'
            WHEN '23' THEN 'private_rented'
            ELSE 'other_rented'
        END AS tenure_group,
        income_class_code,
        SUM(COALESCE(households, 0)) AS households
    FROM {{ ref('stg_housing_survey') }}
    WHERE area_level IN ('prefecture', 'municipality', 'ward')
    GROUP BY ALL
),

covered AS (
    SELECT LEFT(area, 2) AS prefecture, tenure_group, income_class_code, SUM(households) AS households
    FROM src
    WHERE area_level = 'municipality'
    GROUP BY ALL
),

remainder AS (
    SELECT
        p.area,
        'remainder' AS area_level,
        p.tenure_group,
        p.income_class_code,
        GREATEST(p.households - COALESCE(c.households, 0), 0) AS households
    FROM src AS p
    LEFT JOIN covered AS c
        ON LEFT(p.area, 2) = c.prefecture
        AND p.tenure_group = c.tenure_group
        AND p.income_class_code = c.income_class_code
    WHERE p.area_level = 'prefecture'
),

unioned AS (
    SELECT * FROM src
    UNION ALL
    SELECT * FROM remainder
)

SELECT
    area,
    area_level,
    tenure_group,
    income_class_code,
    households,
    SUM(households) OVER (PARTITION BY area, area_level, tenure_group) AS group_households,
    households / NULLIF(SUM(households) OVER (PARTITION BY area, area_level, tenure_group), 0) AS share
FROM unioned
