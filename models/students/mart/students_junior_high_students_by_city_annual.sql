{# 市区町村別の中学校の生徒数。最新の調査年の値と、3 年先までの推計。
   いまいる児童生徒を 1 年に 1 学年ずつ進める。中学 1 年生になるときだけ、市区町村ごとの
   「最新の年の中学 1 年生 ÷ 前の年の小学 6 年生」を掛ける (市外・私立の中学校への進学の分)。 #}
WITH base AS (
    SELECT COALESCE({{ var('students_base_year') or 'NULL' }}, MAX(year)) AS year FROM {{ ref('stg_students_by_grade') }}
),

city AS (
    SELECT
        s.city_code,
        SUM(s.students) FILTER (s.year = b.year AND s.step = 7)
        / NULLIF(SUM(s.students) FILTER (s.year = b.year - 1 AND s.step = 6), 0) AS entry_rate
    FROM {{ ref('stg_students_by_grade') }} AS s
    CROSS JOIN base AS b
    GROUP BY s.city_code
),

forecast AS (
    SELECT
        s.city_code,
        b.year + h.ahead AS year,
        h.ahead,
        SUM(s.students * CASE WHEN s.step <= 6 THEN COALESCE(c.entry_rate, 1) ELSE 1 END) AS students
    FROM {{ ref('stg_students_by_grade') }} AS s
    CROSS JOIN base AS b
    CROSS JOIN (SELECT UNNEST([0, 1, 2, 3]) AS ahead) AS h
    INNER JOIN city AS c ON c.city_code = s.city_code
    WHERE s.year = b.year AND s.step + h.ahead BETWEEN 7 AND 9
    GROUP BY ALL
)

SELECT
    f.city_code,
    n.prefecture,
    n.qualified_name AS city_and_county,
    f.year,
    f.ahead > 0 AS is_forecast,
    ROUND(f.students)::BIGINT AS students
FROM forecast AS f
LEFT JOIN e_stat.code.municipality_names AS n ON n.area_code = f.city_code AND n.valid_to IS NULL
ORDER BY f.city_code, f.year
