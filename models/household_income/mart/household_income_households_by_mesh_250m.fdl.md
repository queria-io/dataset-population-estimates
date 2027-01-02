---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: household_income.households_by_mesh_250m
title:
  ja: 250m メッシュ別 世帯の年間収入階級別世帯数（推計）
  en: Estimated households by annual household income class and 250 m mesh
description:
  ja: '250m メッシュごとの、世帯の年間収入階級（10 区分）別の世帯数の推計です。縦持ちで、1 つのメッシュが年収階級の 10 行になります。


    - 町丁・字等別の推計（households_by_small_area）と同じ年収の分布を使い、持ち家・民営借家・その他の借家の世帯を、建物の種類と世帯数からメッシュに分けます

    - 同じ市区町村で所有の関係が同じなら、どのメッシュでも年収の分布は同じと仮定します。1 つのメッシュの値は目安とし、いくつかのメッシュを足して使ってください

    - 世帯数は 2020 年、年収の分布は 2023 年の調査で、年をまたいで組み合わせています


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Estimated number of households in each 250 m mesh by annual household income
    class (10 classes). The table is in long format: one mesh has 10 rows, one per
    income class.


    - The income distributions are the same as in the estimates by town and block
    area (households_by_small_area). Households in owned, privately rented and other
    rented dwellings are divided among meshes using the types of buildings and the
    number of households

    - Within a municipality, the income distribution is assumed to be the same in
    every mesh for the same tenure. Treat the value of a single mesh as a rough guide
    and add up several meshes

    - The number of households is from 2020 and the income distribution from the 2023
    survey, so data from different years are combined


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- mesh_code
- income_class_code
topics:
- 年収
- 世帯の年間収入
- 所得
- メッシュ
- 推計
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
- name: income_class_code
  title:
    ja: 世帯の年間収入階級コード
    en: Annual household income class code
  description:
    ja: 01 100万円未満 〜 11 1500万円以上の10区分（04 は欠番）。e_stat の housing_survey.households_by_income_class_and_tenure_and_city
      と同じコード
    en: 01 under 1 million yen to 11 15 million yen or more in 10 classes (04 is a
      missing number). Same codes as e_stat's housing_survey.households_by_income_class_and_tenure_and_city
- name: income_class
  title:
    ja: 世帯の年間収入階級
    en: Annual household income class
- name: income_lower
  title:
    ja: 年収階級の下限（万円）
    en: Lower limit of annual income class (ten thousand yen)
  description:
    ja: この金額以上
    en: This amount or more
- name: income_upper
  title:
    ja: 年収階級の上限（万円）
    en: Upper limit of annual income class (ten thousand yen)
  description:
    ja: この金額未満。1500万円以上の行は NULL
    en: Less than this amount. NULL for the "1500万円以上" (15 million yen or more) row
- name: households
  title:
    ja: 世帯数（推計）
    en: Number of households (estimate)
  description:
    ja: 小数第3位に丸めた値
    en: Value rounded to 3 decimal places
- name: general_households
  title:
    ja: 一般世帯数（推計）
    en: Number of private households (estimate)
  description:
    ja: 住宅に住む一般世帯数。小数第1位に丸めた値。年収階級の 10 行に同じ値が入る
    en: Number of private households living in dwellings, rounded to 1 decimal place.
      The same value appears in the 10 rows of income classes
- name: households_share
  title:
    ja: 世帯の割合
    en: Share of households
  description:
    ja: そのメッシュの一般世帯数に対する割合（0〜1）
    en: Share of the private households in the mesh (0-1)
metrics:
- name: households
  agg: sum
  expr: households
---
# 250m メッシュ別 世帯の年間収入階級別世帯数（推計）

250m メッシュごとの、世帯の年間収入階級（10 区分）別の世帯数の推計です。縦持ちで、1 つのメッシュが年収階級の 10 行になります。

## 作り方

1. 建物ごとの推計世帯数（2020 年）を、町丁・字等 × メッシュ × 建物の種類（一戸建、1〜2 階の共同住宅、3 階以上の共同住宅、種類の分からない建物）で足します。これを、250m メッシュの一般世帯数（令和2年国勢調査）と、町丁・字等の建物の種類ごとの世帯数の両方に近づくよう、繰り返し合わせます
2. 町丁・字等の持ち家・民営借家・その他の借家の世帯数（令和2年国勢調査）を、建物の種類ごとの世帯数に分けます。主世帯の 9 割以上が同じ種類の住宅に住む町丁・字等の割合を目安にして、両方の合計に合うまで調整します
3. 1 と 2 を掛けて、メッシュごとの所有の関係別の世帯数にします
4. households_by_small_area と同じ、市区町村の所有の関係別の年収の分布（令和5年住宅・土地統計調査）を掛けて足します

全国の世帯数の合計は、丸めの分を除いて households_by_small_area と一致します。

## 精度

メッシュ別の所有の関係も年収も公表値が無いので、公表値のある丁目で確かめました。丁目が 2 つ以上ある全国の 28,993 の町・字で、丁目別の所有の関係を隠し、町・字の合計から 2 と同じ方法で 134,620 の丁目に分けて、公表値と比べました。差は、丁目ごとの差の絶対値の合計を、正しい値の合計で割った値です。

| 比べた値 | この推計 | 町・字の割合のまま分ける |
|---|---|---|
| 持ち家の世帯数 | 10.5% | 15.9% |
| 民営借家の世帯数 | 18.1% | 23.0% |
| その他の借家の世帯数 | 49.7% | 58.1% |
| 年収階級別の世帯数 | 3.5% | 4.7% |

年収階級別の差は、公表の所有の関係から計算した値との差です。年収の分布そのものの誤差（同じ所有の関係でも場所によって年収が違うこと）は含みません。

メッシュの一般世帯数は、東京都・愛知県・鳥取県・徳島県で国勢調査と比べると、差が 2.4%（合わせる前は 8.6%）でした。公表値は住宅以外に住む一般世帯も含みます。

## 限界

- 同じ市区町村で所有の関係が同じなら、どのメッシュでも年収の分布は同じと仮定します。高級住宅地と団地の差は、所有の関係の違いの分しか出ません
- 1 つのメッシュの値は目安です。商圏などの集計では、いくつかのメッシュを足して使ってください
- 建物の種類の分からない地域では、町丁・字等の中のどのメッシュでも所有の関係の割合がほぼ同じになります
- 世帯数は 2020 年、年収の分布は 2023 年の調査で、年をまたいで組み合わせています
- 年収の分布の選び方と標本調査の限界は、households_by_small_area のガイドと同じです
