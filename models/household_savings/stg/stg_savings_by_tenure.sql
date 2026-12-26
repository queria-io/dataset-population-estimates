{# 全国の世帯の、住居の所有関係別の 1 世帯あたり貯蓄現在高 (2024年全国家計構造調査の総世帯)。e_stat から読む。
   国勢調査の「公営・都市再生機構・公社の借家」に合わせ、公営借家 (22) と都市再生機構・公社等借家 (23) は加重平均で 1 つにする。 #}
SELECT
    CASE tenure_code
        WHEN '1' THEN 'owned'
        WHEN '21' THEN 'private_rented'
        WHEN '24' THEN 'company_housing'
        ELSE 'public_rented'
    END AS tenure_group,
    SUM(households * amount_per_household_yen) / SUM(households) AS savings_per_household_yen
FROM e_stat.household_structure.assets_by_type_and_tenure
WHERE household_type_code = '0'
  AND asset_type_code = '21'
  AND tenure_code IN ('1', '21', '22', '23', '24')
GROUP BY ALL
