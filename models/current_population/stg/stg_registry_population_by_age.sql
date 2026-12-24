{# 住民基本台帳の男女・5歳階級別人口 (各年1月1日、総計 = 日本人住民 + 外国人住民)。e_stat から読む。
   2021 年以降の市区町村 (政令指定都市の区を含む) と都道府県の行。年齢の階級を町丁の国勢調査に合わせて
   16 に束ねる (band 0 = 0〜4歳 … 14 = 70〜74歳、15 = 75歳以上)。
   外国人住民の内訳が非公表の市区町村は、その分が年齢の階級に入っていない。年齢不詳も入っていない。 #}
SELECT
    year,
    reference_date,
    area_level,
    CASE WHEN area_level = 'prefecture' THEN LEFT(area_code, 2) || '000' ELSE area_code END AS city_code,
    prefecture,
    city_and_county,
    CASE sex WHEN 'male' THEN '1' ELSE '2' END AS sex_code,
    LEAST(age_from // 5, 15) AS band,
    SUM(population)::BIGINT AS population
FROM e_stat.resident_registry.population_by_age_and_city_annual
WHERE resident_kind = 'total'
  AND sex <> 'total'
  AND area_level IN ('prefecture', 'municipality')
  AND area_code IS NOT NULL
  AND year >= 2021
GROUP BY ALL
