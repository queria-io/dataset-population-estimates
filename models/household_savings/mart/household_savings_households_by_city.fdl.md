---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: household_savings.households_by_city
title:
  ja: 市区町村別 世帯の貯蓄現在高の階級別世帯数（推計）
  en: Estimated households by savings class and municipality
description:
  ja: '市区町村別に、世帯の貯蓄現在高の 3 区分（300 万円未満・300〜2000 万円・2000 万円以上）ごとの世帯数を推計したテーブルです。縦持ちで、1
    つの市区町村が 3 行になります。


    - 全国の世帯の貯蓄の分布を、市区町村の単身世帯の割合と 1 世帯あたりの課税対象所得で調整しています

    - 人口 15 万以上の市の公表値と比べて精度を確かめました。それより小さい市町村と、特別区の 1 区ごとの誤差は確かめられていません

    - 300〜2000 万円の割合の、市区町村の間の差には意味がありません


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Estimated number of households in each municipality by savings class: under
    3 million yen, 3 to 20 million yen, and 20 million yen or more. The table is in
    long format: one municipality has 3 rows.


    - The national distribution of household savings is adjusted by the share of one-person
    households and the taxable income per household of the municipality.

    - Accuracy was checked against published values for cities with a population of
    150,000 or more. The error for smaller municipalities and for individual special
    wards of Tokyo could not be checked.

    - Differences between municipalities in the share of the 3 to 20 million yen class
    are not meaningful.


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- city_code
- savings_class_code
topics:
- 貯蓄
- 貯蓄現在高
- 資産
- 世帯数
- 市区町村
- 推計
- 商圏分析
columns:
- name: city_code
  title:
    ja: 市区町村コード
    en: Municipality code
  description:
    ja: 5桁。政令指定都市は市のコード、東京都の特別区は区のコード
    en: 5 digits. The code of the city for designated cities, and the code of the
      ward for the special wards of Tokyo
  entity: jp.city
- name: prefecture
  title:
    ja: 都道府県名
    en: Prefecture name
- name: city_and_county
  title:
    ja: 市区町村名
    en: Municipality name
  description:
    ja: 町村は郡の名前から始まる
    en: Names of towns and villages start with the county name
- name: savings_class_code
  title:
    ja: 貯蓄現在高の階級コード
    en: Savings class code
  description:
    ja: 1 300万円未満、2 300〜2000万円、3 2000万円以上
    en: 1 under 3 million yen, 2 3 to 20 million yen, 3 20 million yen or more
- name: savings_class
  title:
    ja: 貯蓄現在高の階級
    en: Savings class
- name: savings_lower
  title:
    ja: 貯蓄現在高の階級の下限
    en: Lower limit of savings class
  description:
    ja: 単位は万円。この金額以上
    en: In 10,000 yen. This amount or more
- name: savings_upper
  title:
    ja: 貯蓄現在高の階級の上限
    en: Upper limit of savings class
  description:
    ja: 単位は万円。この金額未満。2000万円以上の行は NULL
    en: In 10,000 yen. Less than this amount. NULL for the 20 million yen or more
      class
- name: households
  title:
    ja: 世帯数（推計）
    en: Number of households (estimate)
  description:
    ja: 小数第1位に丸めた値。合計を取るときは households_exact を使う
    en: Value rounded to 1 decimal place. Use households_exact for totals
- name: households_exact
  title:
    ja: 世帯数（推計、丸める前）
    en: Number of households (estimate, before rounding)
  description:
    ja: 3 区分を足すと general_households に一致する
    en: The sum of the 3 classes matches general_households
- name: general_households
  title:
    ja: 一般世帯数
    en: Number of private households
  description:
    ja: 令和7年国勢調査の一般世帯数。3 区分の行に同じ値が入る
    en: Number of private households in the 2025 Population Census. The same value
      is in the 3 rows of a municipality
- name: households_share
  title:
    ja: 世帯の割合
    en: Share of households
  description:
    ja: 0〜1。households_exact ÷ general_households
    en: 0-1. households_exact ÷ general_households
- name: taxable_income_per_household_yen
  title:
    ja: 1世帯あたりの課税対象所得
    en: Taxable income per household
  description:
    ja: 単位は円。2024年度の市町村民税の課税対象所得（2023年の所得）÷ 2024年1月1日の住民基本台帳の世帯数。推計に使った値
    en: In yen. Taxable income for the 2024 municipal inhabitant tax (income in 2023)
      divided by the number of households in the Basic Resident Register on January
      1, 2024. Used in the estimate
metrics:
- name: households
  agg: sum
  expr: households
- name: households_exact
  agg: sum
  expr: households_exact
---
# 市区町村別 世帯の貯蓄現在高の階級別世帯数（推計）

市区町村別に、世帯の貯蓄現在高の 3 区分（300 万円未満・300〜2000 万円・2000 万円以上）ごとの世帯数を推計したテーブルです。縦持ちで、1 つの市区町村が 3 行になります。政令指定都市は市、東京都の特別区は区ごとの行です。3 区分を足すと、令和7年国勢調査の一般世帯数に一致します。

## 推計の手順

1. 2024年全国家計構造調査の全国の値から、単身世帯と二人以上の世帯の、貯蓄現在高 19 階級の割合を求めます
2. 市区町村の単身世帯と二人以上の世帯の数（令和7年国勢調査）で足し合わせます
3. 住民基本台帳の 1 世帯あたりの課税対象所得が全国より高い市区町村ほど、貯蓄の多い階級の割合を増やします。階級の割合に「階級の平均の貯蓄額 ^（0.169 × ln(市区町村の 1 世帯あたり所得 ÷ 全国の 1 世帯あたり所得)）」を掛け、合計が 1 になるように割ります
4. 19 階級を 3 区分にまとめ、一般世帯数を掛けます

0.169 は、2019年全国家計構造調査の人口 15 万以上の市の公表値に最も合う値です。

## 精度

2024年全国家計構造調査は、人口 15 万以上の市について貯蓄現在高の階級別の世帯の割合を公表しています。この市の値は推計に使わず、比較に使いました。

公表値は標本調査の値で、1 市の標本は 100〜200 世帯ほどです。そこで、2019 年と 2024 年の 2 回の調査に共通する市の差を本当の差とみなし、標本のぶれと分けました（両年にある 158 市。東京都の特別区は区部の合計で比べた）。

| 区分 | 市による本当の差（標準偏差） | 推計に残る誤差（標準偏差） | 差のうち推計が説明した割合 |
|---|---|---|---|
| 300 万円未満 | 4.5 ポイント | 3.2 ポイント | 50%（90% 区間 11〜92%） |
| 300〜2000 万円 | 1.2 ポイント | 1.7 ポイント | 説明できない |
| 2000 万円以上 | 4.1 ポイント | 2.7 ポイント | 58%（90% 区間 36〜84%） |

300〜2000 万円の割合は、市による差そのものが小さく、推計の差には意味がありません。市区町村を比べるときは、300 万円未満と 2000 万円以上の割合を使ってください。

## 推計の限界

- 人口 15 万未満の市町村と、東京都の特別区の 1 区ごとの値には、比べられる公表値がありません。誤差は上の表より大きい可能性があります
- 市区町村の貯蓄の違いのうち、単身世帯の割合と課税対象所得で説明できる分だけを表します。相続、住宅ローン、年齢構成の違いなどは入っていません
- 少数の人の所得が大きい市区町村では、1 世帯あたりの所得が高くなり、貯蓄の多い世帯の割合が実際より高く出ることがあります
- 貯蓄の割合は 2024 年、課税対象所得は 2023 年の所得、世帯数は 2025 年 10 月 1 日の値で、年をまたいで組み合わせています
- 貯蓄現在高は、預貯金・生命保険などの掛金・有価証券などの合計で、負債を引く前の額です
