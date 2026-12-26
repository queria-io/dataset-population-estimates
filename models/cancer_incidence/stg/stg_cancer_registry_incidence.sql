{# 全国がん登録の最新の診断年の、都道府県 × 性別 × 5 歳階級の罹患数 (上皮内がんを除く)。e_stat から読む。
   収録するのは、市区町村の公表値と比べて確かめた 5 つの部位だけ (mart のガイド「公表値との比較」)。
   band 0 = 0〜4 歳 … 16 = 80〜84 歳、17 = 85 歳以上。年齢不詳は band が NULL。 #}
SELECT
    year,
    site_code,
    site,
    prefecture_code,
    sex,
    LEAST(age_from // 5, 17) AS band,
    SUM(new_cases)::BIGINT AS new_cases
FROM e_stat.cancer_registry.incidence_by_age_and_prefecture_annual
WHERE site_code IN ('C00-C96', 'C16', 'C18-C20', 'C18', 'C33-C34')
  AND prefecture_code IS NOT NULL
  AND year = (SELECT MAX(year) FROM e_stat.cancer_registry.incidence_by_age_and_prefecture_annual)
GROUP BY ALL
