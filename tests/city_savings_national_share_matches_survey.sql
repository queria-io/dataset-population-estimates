-- e_stat の household_structure.households_by_savings_class_and_prefecture の公開まで作らない (dbt_project.yml の household_savings)
{{ config(enabled=false) }}
{# household_savings.households_by_city の全国の割合が、全国家計構造調査の総世帯の割合から 1.5 ポイント以上ずれないこと。
   推計は全国の合計を調査に合わせていない。市区町村の所得による調整が偏ると、ここでずれる。
   国勢調査は調査より単身世帯の割合が高いので、完全には一致しない。2024年の調査での実測の最大のずれは 0.8 ポイント。 #}
WITH estimated AS (
    SELECT savings_lower, savings_upper, SUM(households_exact) / SUM(SUM(households_exact)) OVER () AS share
    FROM {{ ref('household_savings_households_by_city') }}
    GROUP BY savings_lower, savings_upper
),

survey AS (
    SELECT e.savings_lower, SUM(s.share) AS share
    FROM {{ ref('stg_savings_class') }} AS s
    INNER JOIN estimated AS e
        ON s.savings_lower >= e.savings_lower
        AND s.savings_lower < COALESCE(e.savings_upper, 1e9)
    WHERE s.household_type_code = '0'
    GROUP BY e.savings_lower
)

SELECT e.savings_lower, e.share AS estimated, s.share AS published
FROM estimated AS e
LEFT JOIN survey AS s ON e.savings_lower = s.savings_lower
WHERE COALESCE(ABS(e.share - s.share), 1) > 0.015
