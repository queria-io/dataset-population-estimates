{# 全国・都道府県 × 男女 × 職業大分類 × 所得階級の有業者数 (令和4年就業構造基本調査)。職業の符号は国勢調査の A〜L にそろえる。
   class_midpoint は階級の中央の所得 (万円)。上限の無い1500万円以上は 2000 とする。 #}
SELECT
    s.area_code,
    s.sex_code,
    CHR(64 + s.occupation_code::INTEGER) AS occupation_code,
    s.income_class_code,
    ([25, 75, 125, 175, 225, 275, 350, 450, 550, 650, 750, 850, 950, 1125, 1375, 2000])[s.income_class_code::INTEGER] AS class_midpoint,
    s.persons
FROM e_stat.employment_structure.employed_persons_by_income_and_occupation AS s
WHERE s.area_level IN ('national', 'prefecture')
  AND s.sex_code IN ('1', '2')
  AND s.employment_status_code = '0'
  AND s.income_class_code <> '00'
  AND s.occupation_code <> '00'
