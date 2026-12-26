{# 市区町村 × 産業大分類の民営の従業者数を、2012〜2024 年の毎年 6 月 1 日について、前後の経済センサスの間を直線でつないで求める。 #}
WITH day AS (
    SELECT CAST(UNNEST(GENERATE_SERIES(DATE '2012-06-01', DATE '2024-06-01', INTERVAL 1 YEAR)) AS DATE) AS reference_date
),

segment AS (
    SELECT
        *,
        LEAD(census_date) OVER w AS next_date,
        LEAD(employees) OVER w AS next_employees
    FROM {{ ref('stg_employment_census') }}
    WINDOW w AS (PARTITION BY city_code, industry_code ORDER BY census_date)
)

SELECT
    s.city_code,
    n.prefecture,
    n.qualified_name AS city_and_county,
    YEAR(d.reference_date) AS year,
    s.industry_code,
    s.industry_name,
    ROUND(
        s.employees + COALESCE((s.next_employees - s.employees) * (d.reference_date - s.census_date) / (s.next_date - s.census_date), 0)
    )::BIGINT AS employees,
    d.reference_date = s.census_date AS is_census
FROM day AS d
INNER JOIN segment AS s ON d.reference_date >= s.census_date AND (d.reference_date < s.next_date OR s.next_date IS NULL)
LEFT JOIN e_stat.code.municipality_names AS n ON n.area_code = s.city_code AND n.valid_to IS NULL
ORDER BY s.city_code, s.industry_code, year
