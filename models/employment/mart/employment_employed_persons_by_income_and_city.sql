{# 市区町村 × 男女 × 主な仕事の年間所得 5 区分の有業者数。

   1. 職業ごとの所得階級の割合 (全国) を、市区町村と都道府県の職業の構成で足し合わせ、その比を都道府県の割合に掛ける
   2. 1人あたりの課税対象所得が都道府県より高い市区町村ほど、所得の高い階級を増やす。
        重み(市区町村, 階級) = 階級の中央の所得 ^ (弾力性 × ln(市区町村の1人あたり課税対象所得 ÷ 都道府県の値))
   3. 都道府県 × 男女 × 階級の公表値と、市区町村 × 男女の有業者数 (国勢調査の就業者数で都道府県の値を配る) の両方に、
      交互に比を掛けて合わせる。最後に都道府県の値へ合わせる
      公表値が 0 の階級は 0 のままにする
   4. 16 階級を 5 区分にまとめる

   弾力性は var の employment_income_elasticity。2017年就業構造基本調査の市の公表値に最も合う値で、2022年の市の公表値は使っていない。 #}
WITH city AS MATERIALIZED (
    SELECT
        *,
        LN((taxable_income / taxpayers) / (SUM(taxable_income) OVER p / SUM(taxpayers) OVER p)) AS log_ratio
    FROM {{ ref('stg_city_occupation') }}
    WINDOW p AS (PARTITION BY prefecture_code, sex_code, occupation_code)
),

income_share AS (
    SELECT
        sex_code,
        occupation_code,
        income_class_code,
        class_midpoint,
        persons / SUM(persons) OVER (PARTITION BY sex_code, occupation_code) AS share
    FROM {{ ref('stg_income_by_occupation') }}
    WHERE area_code = '00000'
),

prefecture AS (
    SELECT SUBSTR(area_code, 1, 2) AS prefecture_code, sex_code, income_class_code, SUM(persons) AS persons
    FROM {{ ref('stg_income_by_occupation') }}
    WHERE area_code <> '00000'
    GROUP BY ALL
),

-- 職業の構成だけから見込まれる人数
expected AS MATERIALIZED (
    SELECT
        c.prefecture_code,
        c.city_code,
        c.sex_code,
        c.sex,
        i.income_class_code,
        i.class_midpoint,
        c.log_ratio,
        SUM(c.employed_persons * i.share) AS persons
    FROM city AS c
    INNER JOIN income_share AS i USING (sex_code, occupation_code)
    GROUP BY ALL
),

round_0 AS MATERIALIZED (
    SELECT
        e.prefecture_code,
        e.city_code,
        e.sex_code,
        e.sex,
        e.income_class_code,
        p.persons AS prefecture_persons,
        SUM(p.persons) OVER c * SUM(e.persons) OVER c / SUM(e.persons) OVER (PARTITION BY e.prefecture_code, e.sex_code) AS city_persons,
        p.persons * e.persons / SUM(e.persons) OVER (PARTITION BY e.prefecture_code, e.sex_code, e.income_class_code)
            * POWER(e.class_midpoint, {{ var('employment_income_elasticity') }} * e.log_ratio) AS persons
    FROM expected AS e
    INNER JOIN prefecture AS p USING (prefecture_code, sex_code, income_class_code)
    WINDOW c AS (PARTITION BY e.city_code, e.sex_code)
),
{% for i in range(var('employment_income_iterations')) %}
city_{{ i }} AS MATERIALIZED (
    SELECT * REPLACE (persons * city_persons / SUM(persons) OVER (PARTITION BY city_code, sex_code) AS persons)
    FROM round_{{ i }}
),

round_{{ i + 1 }} AS MATERIALIZED (
    SELECT * REPLACE (COALESCE(persons * prefecture_persons / NULLIF(SUM(persons) OVER (PARTITION BY prefecture_code, sex_code, income_class_code), 0), 0) AS persons)
    FROM city_{{ i }}
),
{% endfor %}
income_class(income_class_code, income_class, lower_code, upper_code, income_lower, income_upper) AS (
    VALUES
        ('1', '300万円未満', '01', '06', 0, 300),
        ('2', '300～499万円', '07', '08', 300, 500),
        ('3', '500～699万円', '09', '10', 500, 700),
        ('4', '700～999万円', '11', '13', 700, 1000),
        ('5', '1000万円以上', '14', '16', 1000, NULL)
),

classified AS (
    SELECT
        r.city_code,
        r.sex_code,
        r.sex,
        k.income_class_code,
        k.income_class,
        k.income_lower,
        k.income_upper,
        SUM(r.persons) AS persons
    FROM round_{{ var('employment_income_iterations') }} AS r
    INNER JOIN income_class AS k ON r.income_class_code BETWEEN k.lower_code AND k.upper_code
    GROUP BY ALL
)

SELECT
    c.city_code,
    n.prefecture,
    n.qualified_name AS city_and_county,
    c.sex_code,
    c.sex,
    c.income_class_code,
    c.income_class,
    c.income_lower,
    c.income_upper,
    ROUND(c.persons)::BIGINT AS employed_persons,
    ROUND(c.persons / SUM(c.persons) OVER (PARTITION BY c.city_code, c.sex_code), 4) AS share
FROM classified AS c
LEFT JOIN e_stat.code.municipality_names AS n ON n.area_code = c.city_code AND n.valid_to IS NULL
ORDER BY c.city_code, c.sex_code, c.income_class_code
