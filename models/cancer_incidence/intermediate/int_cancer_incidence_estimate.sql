{{ config(database='scratch') }}
{# 市区町村ごとの罹患数の推計 (丸める前)。小数の人数を持つので公開しない。
   都道府県の男女・年齢階級別の率 (罹患数 ÷ 人口) を市区町村の人口に掛け、都道府県の合計を公表の総数に合わせる
   (性別か年齢が不詳の分も、同じ割合で配る)。 #}
WITH prefecture_population AS (
    SELECT diagnosis_year, prefecture_code, sex, band, SUM(population) AS population
    FROM {{ ref('stg_city_population_by_age') }}
    GROUP BY ALL
),

rates AS (
    SELECT i.year, i.site_code, i.site, i.prefecture_code, i.sex, i.band, i.new_cases / p.population AS rate
    FROM {{ ref('stg_cancer_registry_incidence') }} AS i
    INNER JOIN prefecture_population AS p
        ON p.diagnosis_year = i.year AND p.prefecture_code = i.prefecture_code AND p.sex = i.sex AND p.band = i.band
),

expected AS (
    SELECT r.year, r.site_code, r.site, r.prefecture_code, c.city_code, SUM(r.rate * c.population) AS new_cases
    FROM rates AS r
    INNER JOIN {{ ref('stg_city_population_by_age') }} AS c
        ON c.diagnosis_year = r.year AND c.prefecture_code = r.prefecture_code AND c.sex = r.sex AND c.band = r.band
    GROUP BY ALL
),

published AS (
    SELECT site_code, prefecture_code, SUM(new_cases) AS new_cases
    FROM {{ ref('stg_cancer_registry_incidence') }}
    WHERE sex = 'total'
    GROUP BY ALL
),

city_population AS (
    SELECT diagnosis_year, city_code, SUM(population) AS population
    FROM {{ ref('stg_city_population_by_age') }}
    GROUP BY ALL
)

SELECT
    e.year,
    e.city_code,
    e.prefecture_code,
    e.site_code,
    e.site,
    p.population,
    e.new_cases * t.new_cases / SUM(e.new_cases) OVER (PARTITION BY e.site_code, e.prefecture_code) AS new_cases
FROM expected AS e
INNER JOIN published AS t USING (site_code, prefecture_code)
INNER JOIN city_population AS p ON p.diagnosis_year = e.year AND p.city_code = e.city_code
