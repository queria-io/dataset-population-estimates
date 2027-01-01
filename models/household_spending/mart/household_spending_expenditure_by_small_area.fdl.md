---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: household_spending.expenditure_by_small_area
title:
  ja: 町丁・字等別の消費支出（推計）
  en: Estimated consumption expenditure by town and block area
description:
  ja: '町丁・字等ごとの、住宅に住む一般世帯の 1 か月間の消費支出（円）の推計です。消費支出の合計と 10 大費目を縦に持ちます。


    - item_code が 2101 の行が消費支出の合計です。費目をまたいで足すときは 2101 を除いてください

    - 年収が同じなら、地域によらず支出は同じと仮定します。物価・家賃・車が必要な暮らしなどの地域差は入りません

    - 世帯数は 2020 年、年収の分布は 2023 年、支出は 2019 年の調査で、年をまたいで組み合わせています


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Estimated monthly consumption expenditure (yen) of ordinary households living
    in housing, for each town and block area. The table has the total consumption
    expenditure and the 10 major expense items in long format.


    - The row with item_code 2101 is the total consumption expenditure. Leave it out
    when you add across items

    - Expenditure is assumed to be the same everywhere for the same income. Regional
    differences such as prices, rents, and lifestyles that require a car are not included

    - The number of households is from 2020, the income distribution from 2023, and
    expenditure from the 2019 survey, so data from different years are combined


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- key_code
- item_code
topics:
- 推計
- 消費支出
- 家計
- 町丁目
- 小地域
- 商圏分析
columns:
- name: key_code
  title:
    ja: 町丁・字等コード
    en: Town and block area code
  description:
    ja: e_stat の境界データ boundary.small_area_boundaries の key_code と同じ体系
    en: Same code system as key_code of the e_stat boundary data boundary.small_area_boundaries
  entity: jp.small_area
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
  entity: jp.city
- name: prefecture
  title:
    ja: 都道府県名
    en: Prefecture name
- name: city_and_county
  title:
    ja: 市区町村名
    en: Municipality name
- name: area_name
  title:
    ja: 町丁・字等名
    en: Town and block area name
- name: item_code
  title:
    ja: 費目コード
    en: Expense item code
  description:
    ja: 2101 消費支出、210101 食料、210102 住居、210103 光熱・水道、210104 家具・家事用品、210105 被服及び履物、210106
      保健医療、210107 交通・通信、210108 教育、210109 教養娯楽、210110 その他の消費支出
    en: 2101 consumption expenditure, 210101 food, 210102 housing, 210103 fuel, light
      and water charges, 210104 furniture and household utensils, 210105 clothing
      and footwear, 210106 medical care, 210107 transportation and communication,
      210108 education, 210109 culture and recreation, 210110 other consumption expenditures
- name: item_name
  title:
    ja: 費目
    en: Expense item
- name: monthly_expenditure_yen
  title:
    ja: 1か月間の支出（円、推計）
    en: Monthly expenditure (yen, estimate)
  description:
    ja: 町丁・字等の住宅に住む一般世帯の合計。円に丸めた値
    en: Total for private households living in dwellings in the town and block area.
      Rounded to yen
- name: expenditure_per_household_yen
  title:
    ja: 1世帯当たり1か月間の支出（円、推計）
    en: Monthly expenditure per household (yen, estimate)
  description:
    ja: monthly_expenditure_yen ÷ general_households。一般世帯が 0 の町丁・字等は NULL
    en: monthly_expenditure_yen ÷ general_households. NULL for town and block areas
      (small areas) with 0 private households
- name: general_households
  title:
    ja: 一般世帯数
    en: Number of private households
  description:
    ja: household_income.households_by_small_area の general_households と同じ値
    en: Same value as general_households in household_income.households_by_small_area
- name: is_secret
  title:
    ja: 秘匿の町丁・字等
    en: Suppressed town and block areas
  description:
    ja: household_income.households_by_small_area の is_secret と同じ
    en: Same as is_secret in household_income.households_by_small_area
metrics:
- name: monthly_expenditure_yen
  agg: sum
  expr: monthly_expenditure_yen
---
# 町丁・字等別の消費支出（推計）

町丁・字等ごとの、住宅に住む一般世帯の 1 か月間の消費支出（円）の推計です。消費支出の合計と 10 大費目を縦に持ちます。

町丁・字等の年収階級別の世帯数（household_income.households_by_small_area）に、全国家計構造調査（2019 年、総世帯、全国）の年収階級別の 1 世帯当たり 1 か月間の支出を掛けて足します。

  支出(町丁, 費目) = Σ 年収階級ごとの世帯数 × その年収階級の 1 世帯当たり支出

家計構造調査の年収階級（50 万円刻み）は、世帯数分布で加重平均して、住宅・土地統計調査の 10 階級にまとめます。

推計の限界:
- 年収が同じなら、地域によらず支出は同じと仮定します。物価・家賃・車が必要な暮らしなどの地域差は入りません
- 町丁・字等の年収の分布そのものが推計です（household_income.households_by_small_area の説明を参照してください）
- 世帯数は 2020 年、年収の分布は 2023 年、支出は 2019 年の調査で、年をまたいで組み合わせています
- 世帯人員や世帯主の年齢は考慮しません。単身と二人以上の世帯を分けずに、総世帯の値を使います
- 秘匿の町丁・字等（is_secret）は世帯数が 0 なので支出も 0 になり、その分は合算先の町丁・字等に入ります

item_code が 2101 の行が消費支出の合計で、10 大費目（210101〜210110）を足すとほぼ一致します。費目をまたいで足すときは 2101 を除いてください。年額にするときは 12 を掛けます。
