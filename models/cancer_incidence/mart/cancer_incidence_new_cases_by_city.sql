{# 人数の少ない所を伏せて丸める。幅 (margin) は、8 都県の市区町村の公表値と比べた誤差の、上位 1 割の境
   (人数の大きさごと、mart のガイド「公表値との比較」)。 #}
WITH estimate AS (
    SELECT
        *,
        CASE
            WHEN population < {{ var('cancer_incidence_min_population') }} THEN 'small_population'
            WHEN new_cases < {{ var('cancer_incidence_min_cases') }} THEN 'under_10'
        END AS suppression_reason,
        CASE
            WHEN new_cases < 20 THEN 0.55
            WHEN new_cases < 50 THEN 0.33
            WHEN new_cases < 100 THEN 0.28
            WHEN new_cases < 200 THEN 0.20
            WHEN new_cases < 1000 THEN 0.15
            ELSE 0.10
        END AS margin
    FROM {{ ref('int_cancer_incidence_estimate') }}
),

{# 100 人未満は 10 人単位、100 人以上は上 2 桁に丸める #}
rounded AS (
    SELECT *, CASE WHEN new_cases < 100 THEN 10 ELSE 10 ** (FLOOR(LOG10(new_cases)) - 1) END AS unit
    FROM estimate
)

SELECT
    year,
    city_code,
    site_code,
    site,
    CASE WHEN suppression_reason IS NULL THEN (ROUND(new_cases / unit) * unit)::INTEGER END AS new_cases,
    CASE WHEN suppression_reason IS NULL THEN (FLOOR(new_cases * (1 - margin) / unit) * unit)::INTEGER END AS new_cases_lower,
    CASE WHEN suppression_reason IS NULL THEN (CEIL(new_cases * (1 + margin) / unit) * unit)::INTEGER END AS new_cases_upper,
    suppression_reason
FROM rounded
ORDER BY site_code, city_code
