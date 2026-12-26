{# 町丁・字等で 1 行。施設に住む人は 65 歳以上の人口を超えない。 #}
SELECT key_code, COUNT(*) AS n
FROM {{ ref('care_certification_certified_persons_by_small_area') }}
GROUP BY key_code
HAVING COUNT(*) > 1 OR ANY_VALUE(facility_residents_65_over > population_65_over + 0.1)
