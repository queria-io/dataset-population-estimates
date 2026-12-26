{# 市区町村 × 部位で 1 行。人数を出すのは人口 3 千人以上で推計 10 人以上の行だけで、出さない行には理由が入る。
   出す人数は丸めた値で、幅の中に入る。 #}
SELECT city_code, site_code, 'duplicate' AS problem
FROM {{ ref('cancer_incidence_new_cases_by_city') }}
GROUP BY ALL
HAVING COUNT(*) > 1

UNION ALL
SELECT m.city_code, m.site_code, 'suppression'
FROM {{ ref('cancer_incidence_new_cases_by_city') }} AS m
INNER JOIN {{ ref('int_cancer_incidence_estimate') }} AS e USING (city_code, site_code)
WHERE (m.new_cases IS NOT NULL) <> (
    e.population >= {{ var('cancer_incidence_min_population') }}
    AND e.new_cases >= {{ var('cancer_incidence_min_cases') }}
)

UNION ALL
SELECT city_code, site_code, 'value'
FROM {{ ref('cancer_incidence_new_cases_by_city') }}
WHERE (new_cases IS NULL) <> (suppression_reason IS NOT NULL)
   OR (new_cases IS NULL) <> (new_cases_lower IS NULL)
   OR (new_cases IS NULL) <> (new_cases_upper IS NULL)
   OR new_cases % 10 <> 0
   OR new_cases NOT BETWEEN new_cases_lower AND new_cases_upper
