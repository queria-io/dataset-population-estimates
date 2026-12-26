{# 市区町村 (政令指定都市は市、東京都の区は区) の課税対象所得と、住民基本台帳の世帯数 (2024年1月1日)。e_stat から読む。

   課税対象所得 (C120110) は 2024 年度の市町村民税の所得割の対象で、2024年1月1日に住所がある人の前年の所得。
   13100 は東京都の区部の合計なので除く。 #}
SELECT
    t.area_code AS city_code,
    r.prefecture,
    r.city_and_county,
    t.value * 1000 AS taxable_income_yen,
    r.households AS registry_households
FROM e_stat.social_demographic_statistics.economic_base_by_city_annual AS t
INNER JOIN e_stat.resident_registry.population_by_city_annual AS r
    ON t.area_code = r.area_code AND t.year = r.year
WHERE t.item_code = 'C120110'
  AND t.year = 2024
  AND t.value > 0
  AND t.area_code <> '13100'
  AND r.area_level = 'municipality'
  AND r.resident_kind = 'total'
