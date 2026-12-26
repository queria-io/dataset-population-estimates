{# 男女 × 年齢階級 × 有業・無業 × 行動の種類の全国の行動者率 (令和3年社会生活基本調査)。e_stat から読む。
   年齢階級は stg_leisure_population と同じ符号 (就業状態別の表は 15〜24歳が 1 なので 1 つずらす)。10〜14歳は無業の行に入れる。 #}
SELECT
    sex_code,
    (age_class_code::INTEGER + 1)::VARCHAR AS age_class_code,
    employment_status_code = '1' AS is_employed,
    activity_group,
    activity_code,
    COALESCE(participation_rate, 0) / 100 AS rate
FROM e_stat.time_use.leisure_participation_by_employment_status_and_prefecture
WHERE area_code = '00000'
  AND sex_code IN ('1', '2')
  AND employment_status_code IN ('1', '2')
  AND age_class_code BETWEEN '1' AND '7'
UNION ALL
SELECT sex_code, age_class_code, FALSE, activity_group, activity_code, COALESCE(participation_rate, 0) / 100
FROM e_stat.time_use.leisure_participation_by_age_and_area
WHERE area_code = '00000' AND sex_code IN ('1', '2') AND age_class_code = '1'
