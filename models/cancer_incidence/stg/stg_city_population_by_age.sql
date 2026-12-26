{# 市区町村の男女・年齢階級別の人口 (住民基本台帳、総計)。e_stat から読む。診断年の翌年 1 月 1 日を使う。
   政令指定都市は区の行だけを残す。
   住民のいない北方領土の村は入れない。band の切り方は stg_cancer_registry_incidence と同じ。 #}
WITH population AS (
    SELECT
        year - 1 AS diagnosis_year,
        area_code AS city_code,
        city_and_county,
        prefecture,
        sex,
        LEAST(age_from // 5, 17) AS band,
        SUM(population)::BIGINT AS population
    FROM e_stat.resident_registry.population_by_age_and_city_annual
    WHERE resident_kind = 'total'
      AND sex <> 'total'
      AND area_level = 'municipality'
      AND regexp_matches(city_and_county, '[市区町村]$')
      AND area_code IS NOT NULL
      AND age_from IS NOT NULL
    GROUP BY ALL
    HAVING SUM(population) > 0
),

designated_cities AS (
    SELECT DISTINCT diagnosis_year, prefecture, regexp_extract(city_and_county, '^(.+市).+区$', 1) AS city
    FROM population
    WHERE regexp_matches(city_and_county, '^.+市.+区$')
)

SELECT p.diagnosis_year, p.city_code, LEFT(p.city_code, 2) AS prefecture_code, p.sex, p.band, p.population
FROM population AS p
ANTI JOIN designated_cities AS d
    ON d.diagnosis_year = p.diagnosis_year AND d.prefecture = p.prefecture AND d.city = p.city_and_county
