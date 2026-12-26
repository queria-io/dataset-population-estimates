{# 市区町村の有業者数を足すと、都道府県 × 男女 × 所得 5 区分の公表値に一致する (丸めで市区町村の数だけずれてよい)。
   すべての市区町村 × 男女に 5 区分の行がある。 #}
WITH published AS (
    SELECT
        SUBSTR(area_code, 1, 2) AS prefecture_code,
        sex_code,
        CASE WHEN income_class_code <= '06' THEN '1' WHEN income_class_code <= '08' THEN '2' WHEN income_class_code <= '10' THEN '3'
            WHEN income_class_code <= '13' THEN '4' ELSE '5' END AS income_class_code,
        SUM(persons) AS persons
    FROM {{ ref('stg_income_by_occupation') }}
    WHERE area_code <> '00000'
    GROUP BY ALL
),

estimated AS (
    SELECT SUBSTR(city_code, 1, 2) AS prefecture_code, sex_code, income_class_code, SUM(employed_persons) AS persons, COUNT(*) AS cities
    FROM {{ ref('employment_employed_persons_by_income_and_city') }}
    GROUP BY ALL
)

SELECT prefecture_code || ' ' || sex_code || ' ' || income_class_code AS key
FROM published
FULL JOIN estimated USING (prefecture_code, sex_code, income_class_code)
WHERE published.persons IS NULL OR estimated.persons IS NULL OR ABS(published.persons - estimated.persons) > cities
UNION ALL
SELECT city_code || ' ' || sex_code
FROM {{ ref('employment_employed_persons_by_income_and_city') }}
GROUP BY city_code, sex_code
HAVING COUNT(*) <> 5
