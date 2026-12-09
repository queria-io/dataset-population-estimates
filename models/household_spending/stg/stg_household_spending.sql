{# 全国の年間収入階級別 1世帯当たり1か月間の消費支出と10大費目 (2019年全国家計構造調査)。e_stat から読む。 #}
SELECT income_class_code, income_lower, income_upper, item_code, item_name, expenditure, households
FROM e_stat.household_structure.expenditure_by_income_class
WHERE NOT is_reclassified
  AND income_class_code <> '00'
