{{ config(materialized="ephemeral") }}
{# 市区町村 (政令指定都市は区) と、介護保険の保険者の対応。広域連合・一部事務組合は構成市町村の表、
   政令指定都市の区は、同じ 3 桁で始まり区より小さい市のコードで当てる。 #}
WITH city AS (
    SELECT DISTINCT key_code AS city_code FROM {{ ref('stg_care_certification_population') }} WHERE is_city
),

insurer AS (
    SELECT DISTINCT insurer FROM {{ ref('stg_care_certification_certified') }}
),

found AS (
    SELECT city_code, insurer FROM city INNER JOIN insurer ON insurer = city_code
    UNION
    SELECT area_code, prefecture_code || insurer_name FROM e_stat.long_term_care_insurance.union_municipalities
)

SELECT * FROM found
UNION ALL
SELECT city_code, MAX(insurer)
FROM city
INNER JOIN insurer ON LEFT(insurer, 3) = LEFT(city_code, 3) AND insurer < city_code AND insurer LIKE '__1_0'
WHERE city_code NOT IN (SELECT city_code FROM found)
GROUP BY city_code
