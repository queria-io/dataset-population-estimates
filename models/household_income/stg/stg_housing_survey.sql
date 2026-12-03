{# 市区町村の年収階級・住宅の所有の関係別主世帯数 (令和5年住宅・土地統計調査)。e_stat から読む。 #}
SELECT
    area,
    area_level,
    tenure_code,
    income_class_code,
    income_class,
    income_lower,
    income_upper,
    households
FROM e_stat.housing_survey.municipality_income_tenure
WHERE tenure_code IN ('1', '21', '22', '23', '24')
  AND income_class_code <> '00'
