{# 丸める前の推計を都道府県ごとに足すと、全国がん登録の都道府県の公表値に一致する。
   47 都道府県 × 5 部位がそろっていることも確かめる。 #}
WITH estimate AS (
    SELECT prefecture_code, site_code, SUM(new_cases) AS new_cases
    FROM {{ ref('int_cancer_incidence_estimate') }}
    GROUP BY ALL
),

published AS (
    SELECT prefecture_code, site_code, SUM(new_cases) AS new_cases
    FROM {{ ref('stg_cancer_registry_incidence') }}
    WHERE sex = 'total'
    GROUP BY ALL
)

SELECT prefecture_code, site_code, e.new_cases AS estimate, p.new_cases AS published
FROM estimate AS e
FULL JOIN published AS p USING (prefecture_code, site_code)
WHERE NOT COALESCE(ABS(e.new_cases - p.new_cases) < 0.01, false)

UNION ALL
SELECT 'count', NULL, COUNT(*), 47 * 5
FROM estimate
HAVING COUNT(*) <> 47 * 5
