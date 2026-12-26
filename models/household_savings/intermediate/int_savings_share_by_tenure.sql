{# 住居の所有関係別の、世帯の貯蓄現在高の 3 区分の割合 (全国)。

   調査は所有関係別には平均の貯蓄額だけを公表し、階級別の割合を公表していない。そこで総世帯の 19 階級の割合に
   「階級の平均の貯蓄額 ^ 指数」を掛け、合計が 1 になるように割った分布のうち、平均が所有関係別の公表値に
   最も近くなる指数を 0.001 刻みで選ぶ。市区町村別の表が所得で調整するときと同じ形の重み。 #}
WITH national AS (
    SELECT savings_lower, share, mean_savings_yen
    FROM {{ ref('stg_savings_class') }}
    WHERE household_type_code = '0'
),

tilted AS (
    SELECT
        e.i / 1000.0 AS exponent,
        n.savings_lower,
        n.mean_savings_yen,
        n.share * POWER(n.mean_savings_yen / 1e7, e.i / 1000.0) AS weight
    FROM national AS n
    CROSS JOIN range(-1000, 1001) AS e(i)
),

fitted AS (
    SELECT
        exponent,
        SUM(weight * mean_savings_yen) / SUM(weight) AS mean_savings_yen,
        SUM(weight) FILTER (WHERE savings_lower < 300) / SUM(weight) AS share_1,
        SUM(weight) FILTER (WHERE savings_lower >= 300 AND savings_lower < 2000) / SUM(weight) AS share_2,
        SUM(weight) FILTER (WHERE savings_lower >= 2000) / SUM(weight) AS share_3
    FROM tilted
    GROUP BY exponent
),

chosen AS (
    SELECT t.tenure_group, t.savings_per_household_yen, f.*
    FROM {{ ref('stg_savings_by_tenure') }} AS t
    CROSS JOIN fitted AS f
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY t.tenure_group ORDER BY ABS(f.mean_savings_yen - t.savings_per_household_yen), f.exponent
    ) = 1
)

SELECT tenure_group, savings_per_household_yen, mean_savings_yen AS fitted_savings_yen, v.savings_class_code, v.share
FROM chosen
CROSS JOIN LATERAL (VALUES ('1', share_1), ('2', share_2), ('3', share_3)) AS v(savings_class_code, share)
