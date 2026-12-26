{# すべての市区町村 × 産業大分類に、2012〜2024 年の 13 行がある。調査の年の全国の合計は 5,000 万人を下回らない
   (元の表の項目コードや経営組織の区分が変わって値が抜けたときに落ちる)。 #}
SELECT city_code || ' ' || industry_code AS key
FROM {{ ref('employment_employees_by_city_and_industry_annual') }}
GROUP BY city_code, industry_code
HAVING COUNT(*) <> 13 OR COUNT(DISTINCT year) <> 13
UNION ALL
SELECT '全国 ' || year
FROM {{ ref('employment_employees_by_city_and_industry_annual') }}
GROUP BY year
HAVING SUM(employees) < 50000000
