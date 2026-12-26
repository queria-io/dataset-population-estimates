{# 全国の世帯の、単身・二人以上別の貯蓄現在高階級の割合と、階級の平均の貯蓄額 (2024年全国家計構造調査)。e_stat から読む。
   平均の貯蓄額は総世帯の値を使う。 #}
SELECT
    household_type_code,
    savings_lower,
    savings_upper,
    households / SUM(households) OVER (PARTITION BY household_type_code) AS share,
    MAX(savings_per_household_yen) FILTER (WHERE household_type_code = '0')
        OVER (PARTITION BY savings_class_code) AS mean_savings_yen
FROM e_stat.household_structure.households_by_savings_class_and_prefecture
WHERE area_code = '00000'
  AND savings_class_code <> '00'
