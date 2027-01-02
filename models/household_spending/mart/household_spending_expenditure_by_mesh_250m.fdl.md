---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: household_spending.expenditure_by_mesh_250m
title:
  ja: 250m メッシュ別の消費支出（推計）
  en: Estimated consumption expenditure by 250 m mesh
description:
  ja: '250m メッシュごとの、住宅に住む一般世帯の 1 か月間の消費支出（円）の推計です。消費支出の合計と 10 大費目を縦に持ちます。


    - item_code が 2101 の行が消費支出の合計です。費目をまたいで足すときは 2101 を除いてください

    - 年収が同じなら、地域によらず支出は同じと仮定します。物価・家賃・車が必要な暮らしなどの地域差は入りません

    - 世帯数は 2020 年、年収の分布は 2023 年、支出は 2019 年の調査で、年をまたいで組み合わせています


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Estimated monthly consumption expenditure (yen) of private households living
    in dwellings, for each 250 m mesh. The table has the total consumption expenditure
    and the 10 major expense items in long format.


    - The row with item_code 2101 is the total consumption expenditure. Leave it out
    when you add across items

    - Expenditure is assumed to be the same everywhere for the same income. Regional
    differences such as prices, rents, and lifestyles that require a car are not included

    - The number of households is from 2020, the income distribution from 2023, and
    expenditure from the 2019 survey, so data from different years are combined


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- mesh_code
- item_code
topics:
- 推計
- 消費支出
- 家計
- メッシュ
- 商圏分析
- GIS
columns:
- name: mesh_code
  title:
    ja: 250m メッシュコード
    en: 250 m mesh code
  description:
    ja: 4 分の 1 地域メッシュ（10 桁）。一般世帯数を丸めて 0 になるメッシュは行が無い
    en: Quarter grid square (10 digits). Meshes whose private households round to
      0 have no row
  entity: jp.mesh
- name: mesh_80km_code
  title:
    ja: 1 次メッシュコード
    en: 1st-level mesh code
  description:
    ja: mesh_code の上 4 桁。範囲を絞ると速く読める
    en: First four digits of mesh_code. Filtering by it makes reads faster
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
    ja: メッシュの住宅に住む一般世帯の合計。円に丸めた値
    en: Total for private households living in dwellings in the mesh. Rounded to yen
- name: expenditure_per_household_yen
  title:
    ja: 1世帯当たり1か月間の支出（円、推計）
    en: Monthly expenditure per household (yen, estimate)
- name: general_households
  title:
    ja: 一般世帯数（推計）
    en: Number of private households (estimate)
  description:
    ja: household_income.households_by_mesh_250m の general_households と同じ値
    en: Same value as general_households in household_income.households_by_mesh_250m
metrics:
- name: monthly_expenditure_yen
  agg: sum
  expr: monthly_expenditure_yen
---
# 250m メッシュ別の消費支出（推計）

250m メッシュごとの、住宅に住む一般世帯の 1 か月間の消費支出（円）の推計です。消費支出の合計と 10 大費目を縦に持ちます。

## 作り方

メッシュの年収階級別の世帯数（household_income.households_by_mesh_250m）に、全国家計構造調査（2019 年、総世帯、全国）の年収階級別の 1 世帯当たり 1 か月間の支出を掛けて足します。支出の値は、町丁・字等別の expenditure_by_small_area と同じです。

  支出(メッシュ, 費目) = Σ 年収階級ごとの世帯数 × その年収階級の 1 世帯当たり支出

全国の合計は、丸めの分を除いて expenditure_by_small_area と一致します。

## 精度

メッシュ別の支出の公表値はありません。世帯をメッシュに分けることで生じる誤差は、households_by_mesh_250m のガイドにある丁目の試験で確かめました。丁目ごとの消費支出の合計の差は 1.1% です（町・字の割合のまま分けると 1.6%）。年収の分布と 1 世帯当たりの支出の地域差による誤差は含みません。

## 限界

- 年収が同じなら、地域によらず支出は同じと仮定します。物価・家賃・車が必要な暮らしなどの地域差は入りません
- メッシュの年収の分布そのものが推計です。1 つのメッシュの値は目安とし、いくつかのメッシュを足して使ってください
- 世帯数は 2020 年、年収の分布は 2023 年、支出は 2019 年の調査で、年をまたいで組み合わせています
- 世帯人員や世帯主の年齢は考慮しません。単身と二人以上の世帯を分けずに、総世帯の値を使います

item_code が 2101 の行が消費支出の合計で、10 大費目（210101〜210110）を足すとほぼ一致します。費目をまたいで足すときは 2101 を除いてください。年額にするときは 12 を掛けます。
