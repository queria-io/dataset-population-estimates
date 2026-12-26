{# 保険者ごとの第 1 号被保険者の認定者数 (介護保険事業状況報告、年度末)。1 行が 保険者 × 年齢階級。
   band は 65〜69 歳 = 13 … 85〜89 歳 = 17、90 歳以上 = 18。heavy は要介護 3〜5 の人数。 #}
SELECT
    COALESCE(area_code, prefecture_code || insurer_name) AS insurer,
    LEAST(CAST(LEFT(age_group, 2) AS INTEGER) // 5, 18) AS band,
    SUM(value) FILTER (care_level = '合計') AS certified,
    SUM(value) FILTER (care_level IN ('要介護3', '要介護4', '要介護5')) AS heavy
FROM e_stat.long_term_care_insurance.certified_persons_by_insurer_annual
WHERE fiscal_year = {{ var('care_certification_fiscal_year') }}
  AND insurer_kind <> 'nationwide'
  AND insured_category = '第1号被保険者'
  AND age_group IS NOT NULL
GROUP BY ALL
