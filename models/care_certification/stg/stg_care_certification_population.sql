{# 町丁・字等と市区町村の 65 歳以上の人口 (令和7年国勢調査)。1 行が 地域 × 年齢階級。
   町丁・字等は末端だけを残す: 丁目に分かれる町は丁目 (11 桁)、分かれない町は町 (9 桁)。
   秘匿の町丁・字等は 0 になり、その人口は市区町村の行にだけ入る。 #}
WITH population AS (
    SELECT
        area_code AS key_code,
        area_level = 'municipality' AS is_city,
        ANY_VALUE(area_name) AS area_name,
        LEAST(age_from // 5, 18) AS band,
        SUM(COALESCE(value, 0)) AS population
    FROM e_stat.census.population_by_age_and_small_area_2025
    WHERE sex = 'total' AND age_level = 'five_year' AND age_from >= 65
    GROUP BY ALL
)

SELECT *
FROM population
WHERE is_city OR LENGTH(key_code) = 11 OR key_code NOT IN (SELECT LEFT(key_code, 9) FROM population WHERE LENGTH(key_code) = 11)
