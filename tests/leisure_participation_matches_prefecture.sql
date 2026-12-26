{# 市区町村の行動者数を足すと、都道府県 × 男女 × 行動の種類の公表の行動者率 × 人口に一致する (丸めで市区町村の数だけずれてよい)。 #}
WITH estimated AS (
    SELECT SUBSTR(city_code, 1, 2) || '000' AS area_code, sex_code, activity_group, activity_code, SUM(participants) AS participants, SUM(population) AS population, COUNT(*) AS cities
    FROM {{ ref('leisure_participation_participants_by_city_and_activity') }}
    GROUP BY ALL
)

SELECT p.area_code || ' ' || p.sex_code || ' ' || p.activity_group || ' ' || p.activity_code AS key
FROM e_stat.time_use.leisure_participation_by_age_and_area AS p
LEFT JOIN estimated AS e USING (area_code, sex_code, activity_group, activity_code)
WHERE p.area_level = 'prefecture' AND p.sex_code IN ('1', '2') AND p.age_class_code = '0'
  AND (e.participants IS NULL OR ABS(e.participants - p.participation_rate / 100 * e.population) > e.cities)
