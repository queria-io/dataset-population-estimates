{# 町丁・字等ごとの、介護保険施設に住む人の数。施設の定員を境界の中で合計し、国勢調査の施設等の世帯人員が
   分かる町丁・字等ではそれを上限にする。 #}
SELECT
    a.key_code,
    LEAST(SUM(f.capacity), COALESCE(ANY_VALUE(c.household_members_institutional), SUM(f.capacity))) AS residents
FROM {{ ref('stg_care_certification_facility') }} AS f
INNER JOIN {{ ref('stg_small_area') }} AS a ON ST_Contains(a.geometry, ST_Point(f.longitude, f.latitude))
LEFT JOIN e_stat.census.population_and_households_by_small_area_2025 AS c ON c.area_code = a.key_code
GROUP BY a.key_code
