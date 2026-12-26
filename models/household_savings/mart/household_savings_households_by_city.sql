{# 市区町村別・世帯の貯蓄現在高の 3 区分別の世帯数。

   1. 全国の世帯の貯蓄現在高階級 (19 区分) の割合を、単身と二人以上の世帯に分けて持つ (全国家計構造調査)。
      市区町村の単身と二人以上の世帯数 (国勢調査) で足し合わせる
   2. 住民基本台帳の 1 世帯あたりの課税対象所得が全国より高い市区町村ほど、貯蓄の多い階級の割合を増やす。
        重み(市区町村, 階級) = 階級の平均の貯蓄額 ^ (弾力性 × ln(市区町村の1世帯あたり所得 ÷ 全国の1世帯あたり所得))
      割合に重みを掛け、合計が 1 になるように割る
   3. 19 区分を 3 区分にまとめ、市区町村の一般世帯数を掛ける

   弾力性は var の household_savings_income_elasticity。2019年全国家計構造調査の人口15万以上の市の公表値に
   最も合う値で、2024年の公表値は使っていない。 #}
{% set elasticity = var('household_savings_income_elasticity') %}

WITH city AS (
    SELECT *
    FROM {{ ref('stg_city_taxable_income') }}
),

-- 国勢調査は政令指定都市を区で持つので、市の名前で市にまとめる
city_households AS (
    SELECT
        c.city_code,
        SUM(h.general_households) AS general_households,
        SUM(h.one_person_households) AS one_person_households
    FROM {{ ref('stg_city_household_size') }} AS h
    INNER JOIN city AS c
        ON h.area_code = c.city_code
        OR (
            h.area_code NOT IN (SELECT city_code FROM city)
            AND LEFT(h.area_code, 2) = LEFT(c.city_code, 2)
            AND starts_with(h.area_name, c.city_and_county)
        )
    GROUP BY c.city_code
),

relative_income AS (
    SELECT
        city_code,
        taxable_income_yen / registry_households AS taxable_income_per_household_yen,
        LN(
            (taxable_income_yen / registry_households)
            / (SUM(taxable_income_yen) OVER () / SUM(registry_households) OVER ())
        ) AS log_ratio
    FROM city
),

weighted AS (
    SELECT
        h.city_code,
        s.savings_lower,
        SUM(
            CASE s.household_type_code
                WHEN '1' THEN h.general_households - h.one_person_households
                ELSE h.one_person_households
            END * s.share
        ) * POWER(ANY_VALUE(s.mean_savings_yen), {{ elasticity }} * ANY_VALUE(i.log_ratio)) AS weight
    FROM city_households AS h
    INNER JOIN relative_income AS i ON h.city_code = i.city_code
    CROSS JOIN {{ ref('stg_savings_class') }} AS s
    WHERE s.household_type_code IN ('1', '2')
    GROUP BY h.city_code, s.savings_lower
),

classes AS (
    SELECT * FROM (VALUES
        ('1', '300万円未満', 0, 300),
        ('2', '300～2000万円', 300, 2000),
        ('3', '2000万円以上', 2000, NULL)
    ) AS v(savings_class_code, savings_class, savings_lower, savings_upper)
),

class_weights AS (
    SELECT
        w.city_code,
        k.savings_class_code,
        k.savings_class,
        k.savings_lower,
        k.savings_upper,
        SUM(w.weight) AS weight
    FROM weighted AS w
    INNER JOIN classes AS k
        ON w.savings_lower >= k.savings_lower
        AND w.savings_lower < COALESCE(k.savings_upper, 1e9)
    GROUP BY ALL
),

shares AS (
    SELECT * EXCLUDE (weight), weight / SUM(weight) OVER (PARTITION BY city_code) AS share
    FROM class_weights
)

SELECT
    s.city_code,
    c.prefecture,
    c.city_and_county,
    s.savings_class_code,
    s.savings_class,
    s.savings_lower,
    s.savings_upper,
    ROUND(h.general_households * s.share, 1) AS households,
    h.general_households * s.share AS households_exact,
    h.general_households::BIGINT AS general_households,
    ROUND(s.share, 4) AS households_share,
    ROUND(i.taxable_income_per_household_yen)::BIGINT AS taxable_income_per_household_yen
FROM shares AS s
INNER JOIN city AS c ON s.city_code = c.city_code
INNER JOIN city_households AS h ON s.city_code = h.city_code
INNER JOIN relative_income AS i ON s.city_code = i.city_code
ORDER BY s.city_code, s.savings_class_code
