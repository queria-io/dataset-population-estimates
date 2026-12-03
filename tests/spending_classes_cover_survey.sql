{# 全国家計構造調査の年収階級は、どれも住宅・土地統計調査の10階級のどれか1つに入ること。
   抜けると支出が低く、重なると高く出る。費目ごとに、10階級がそろい、使った階級の数の合計が
   家計構造調査の階級の数に一致するかを見る。 #}
SELECT item_code, COUNT(*) AS classes, SUM(survey_classes) AS survey_classes
FROM {{ ref('spending_by_income_class') }}
GROUP BY item_code
HAVING COUNT(*) <> (SELECT COUNT(DISTINCT income_class_code) FROM {{ ref('stg_housing_survey') }})
    OR SUM(survey_classes) <> (SELECT COUNT(DISTINCT income_class_code) FROM {{ ref('stg_household_spending') }})
