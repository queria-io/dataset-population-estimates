-- e_stat の household_structure.households_by_savings_class_and_prefecture の公開まで作らない (dbt_project.yml の household_savings)
{{ config(enabled=false) }}
{# household_savings.households_by_city は市区町村 × 貯蓄 3 区分で 1 行で、足すと国勢調査の一般世帯数に一致すること。
   結果が 0 行ならテスト成功。政令指定都市の区が市にまとまらない、または 2 つの市に入ると、全国の合計がずれる。 #}
WITH city AS (
    SELECT
        city_code,
        COUNT(*) AS n,
        COUNT(DISTINCT savings_class_code) AS classes,
        SUM(households_exact) AS estimated,
        ANY_VALUE(general_households) AS published
    FROM {{ ref('household_savings_households_by_city') }}
    GROUP BY city_code
)

SELECT city_code, n, estimated, published
FROM city
WHERE n <> 3 OR classes <> 3 OR ABS(estimated - published) > 0.01

UNION ALL

SELECT 'national', COUNT(*), SUM(estimated), (SELECT SUM(general_households) FROM {{ ref('stg_city_household_size') }})
FROM city
HAVING ABS(SUM(estimated) - (SELECT SUM(general_households) FROM {{ ref('stg_city_household_size') }})) > 1
    OR COUNT(*) <> 1741
