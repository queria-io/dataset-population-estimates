{# 町丁・字等別の要介護・要支援の認定者数。
   施設に住む人を人口から引き、残りの人口に、保険者の認定者の全員を年齢 6 階級別の率で配る。
   施設に住む人の年齢は、その保険者の要介護 3〜5 の認定者の年齢構成で分け、階級の人口を上限にする。 #}
WITH small AS (
    SELECT
        i.insurer,
        i.city_code,
        p.key_code,
        p.area_name,
        p.band,
        p.population,
        LEAST(p.population, COALESCE(f.residents, 0) * c.heavy / SUM(c.heavy) OVER (PARTITION BY p.key_code)) AS residents
    FROM {{ ref('stg_care_certification_population') }} AS p
    INNER JOIN {{ ref('int_care_certification_insurer') }} AS i ON i.city_code = LEFT(p.key_code, 5)
    INNER JOIN {{ ref('stg_care_certification_certified') }} AS c ON c.insurer = i.insurer AND c.band = p.band
    LEFT JOIN {{ ref('int_care_certification_facility_residents') }} AS f ON f.key_code = p.key_code
    WHERE NOT p.is_city
),

total AS (
    SELECT i.insurer, p.band, SUM(p.population) AS population
    FROM {{ ref('stg_care_certification_population') }} AS p
    INNER JOIN {{ ref('int_care_certification_insurer') }} AS i ON i.city_code = p.key_code
    WHERE p.is_city
    GROUP BY ALL
),

rate AS (
    SELECT t.insurer, t.band, ANY_VALUE(c.certified) / NULLIF(ANY_VALUE(t.population) - SUM(s.residents), 0) AS rate
    FROM total AS t
    INNER JOIN small AS s ON s.insurer = t.insurer AND s.band = t.band
    INNER JOIN {{ ref('stg_care_certification_certified') }} AS c ON c.insurer = t.insurer AND c.band = t.band
    GROUP BY t.insurer, t.band
),

city AS (
    SELECT area_code AS city_code, prefecture, qualified_name AS city_and_county
    FROM e_stat.code.municipality_names
    WHERE valid_to IS NULL
)

SELECT
    s.key_code,
    s.city_code,
    ANY_VALUE(city.prefecture) AS prefecture,
    ANY_VALUE(city.city_and_county) AS city_and_county,
    ANY_VALUE(s.area_name) AS area_name,
    ROUND(SUM((s.population - s.residents) * COALESCE(r.rate, 0)), 1) AS certified_persons,
    SUM(s.population)::BIGINT AS population_65_over,
    ROUND(SUM(s.residents), 1) AS facility_residents_65_over
FROM small AS s
INNER JOIN rate AS r ON r.insurer = s.insurer AND r.band = s.band
LEFT JOIN city ON city.city_code = s.city_code
GROUP BY s.key_code, s.city_code
ORDER BY s.key_code
