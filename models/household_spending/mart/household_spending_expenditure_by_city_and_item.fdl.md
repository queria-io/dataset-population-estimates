---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: household_spending.expenditure_by_city_and_item
title:
  ja: 市区町村別・品目別の 1 世帯当たりの支出（推計）
  en: Estimated expenditure per household by municipality and item
description:
  ja: '食パン・ガソリン・灯油など家計調査の 677 項目について、二人以上の世帯の 1 世帯当たりの年間の支出金額を市区町村ごとに持つテーブルです。値は 2021〜2025
    年の平均の推計です。


    - 家計調査が公表している 52 都市の値から、距離・所得・65 歳以上の割合の近さで推計しています。特産品や店の有無による差は入りません

    - 分類は入れ子です。段（item_level）の違う行を一緒に足すと重なります

    - 人口 5 万未満の市町村の平均を公表値と比べた差は 9.2% です（全国平均のままは 21.0%）。市町村ごとの差は確かめていません


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。


    出典: 総務省統計局「家計調査」「社会・人口統計体系」「令和2年国勢調査」を Queria が加工して作成。'
  en: 'Annual expenditure per household of two or more persons on 677 items of the
    Family Income and Expenditure Survey, such as bread, gasoline, and kerosene, by
    municipality. Values are estimates of the average for 2021 to 2025.


    - Estimated from the published values of 52 cities, using closeness in distance,
    income, and share of people aged 65 and over. Local products and the presence
    of shops are not reflected

    - The classification is nested. Do not add rows of different levels (item_level)

    - The average of municipalities with fewer than 50,000 people differs from the
    published value by 9.2% (21.0% with the national average as it is). The difference
    for each municipality has not been checked


    The full method, accuracy and limits are in the guide for this table.


    Source: Processed by Queria from the "Family Income and Expenditure Survey", the
    "System of Social and Demographic Statistics", and the "2020 Population Census"
    (Statistics Bureau).'
primary_key:
- city_code
- item_code
topics:
- 推計
- 消費支出
- 家計
- 家計調査
- 品目
- 商圏分析
temporal_coverage:
  start: '2021'
  end: '2025'
columns:
- name: city_code
  title:
    ja: 市区町村コード
    en: Municipality code
  description:
    ja: 標準地域コード5桁。政令指定都市は市、東京都は特別区
    en: Five-digit standard area code. Cities for designated cities, and special wards
      for Tokyo
  entity: jp.city
- name: prefecture
  title:
    ja: 都道府県名
    en: Prefecture
- name: city_and_county
  title:
    ja: 市区町村名
    en: Municipality
- name: item_code
  title:
    ja: 品目コード
    en: Item code
  description:
    ja: e_stat.household.expenditure_by_item と同じ符号。001100000 は消費支出の合計
    en: Same codes as e_stat.household.expenditure_by_item. 001100000 is total consumption
      expenditure
- name: item_name
  title:
    ja: 品目
    en: Item
- name: item_level
  title:
    ja: 分類の段
    en: Classification level
  description:
    ja: 1 が最も大きい分類、5 が最も細かい品目
    en: 1 is the broadest level and 5 is the most detailed
- name: parent_item_code
  title:
    ja: 1 つ上の分類の品目コード
    en: Parent item code
- name: annual_expenditure_yen
  title:
    ja: 推計の年間の支出金額
    en: Estimated annual expenditure
  description:
    ja: 円。二人以上の世帯の 1 世帯当たり
    en: Yen per household of two or more persons
- name: national_expenditure_yen
  title:
    ja: 全国の年間の支出金額
    en: National annual expenditure
  description:
    ja: 円。同じ品目の公表値の 5 年平均。どの市区町村の行にも同じ値が入る
    en: Yen. Five-year average of the published value for the item. The same value
      is in every municipality row
---
# 市区町村別・品目別の 1 世帯当たりの支出（推計）

家計調査の品目分類の 677 項目（食パン、ガソリン、灯油、鉄道通勤定期代など）について、1 世帯当たりの年間の支出金額を市区町村ごとに持つテーブルです。対象は二人以上の世帯で、金額は 2021〜2025 年の平均です。1 行が 1 つの市区町村 × 品目です。値はすべて推計値です。

家計調査が市の値を公表しているのは、県庁所在市と政令指定都市の 52 都市（東京都は特別区全体）だけです。このテーブルは、その 52 都市の値からほかの市区町村の値を推計します。

作り方:
1. 52 都市の品目ごとの「全国平均との差」に重みを掛けて足し、市区町村の「全国平均との差」にします。重みは、距離が近い都市と、1 人あたりの課税対象所得・65 歳以上の割合が近い都市ほど大きくなります（ガウス過程回帰）
2. 人口で重み付けした平均が全国の公表値に一致するように、品目ごとに同じ金額を足し引きします。0 円を下回る値は 0 円にします

使い方と限界:
- 分類は入れ子です。`item_level` が 1 で `item_code` が 010000000〜100000000 の行が 10 大費目、001100000 が消費支出の合計です。段の違う行を一緒に足すと重なります。下の段は `parent_item_code` でたどれます
- 単身世帯は含みません。市区町村の合計の金額を求めるときは、二人以上の世帯の数を掛けます
- 市区町村の差は、地域・所得・年齢構成だけで付けています。その町だけの特産品や店の有無による差は入りません
- 家計調査は標本調査で、都市ごとの調査世帯は 100 世帯前後です。支出の少ない品目は、元の値のぶれが残ります
- 所得と 65 歳以上の割合が 52 都市の範囲を外れる市区町村は、範囲の端の値で計算します。所得の高い東京都の区どうしは、ほぼ同じ値になります
- 県庁所在市と政令指定都市の値も推計値で、公表値とは一致しません。公表値は `e_stat.household.expenditure_by_item` にあります
- 政令指定都市は市の行、東京都は特別区ごとの行です

精度: 推計値と公表値の差の合計を、支出の合計で割った割合です。小さいほど公表値に近いことを表します。細かい品目は、いちばん下の段の 500 品目です。

| | 全国平均のまま | この表 |
| --- | --- | --- |
| 52 都市を 1 つずつ隠して推計、10 大費目 | 9.4% | 6.6% |
| 52 都市を 1 つずつ隠して推計、細かい品目 | 21.5% | 16.6% |
| 大都市（政令指定都市と特別区）の平均、細かい品目 | 14.6% | 4.4% |
| 中都市（人口 15 万以上）の平均、細かい品目 | 3.7% | 3.6% |
| 小都市Ａ（5 万以上 15 万未満）の平均、細かい品目 | 8.2% | 4.7% |
| 小都市Ｂ・町村（5 万未満）の平均、細かい品目 | 21.0% | 9.2% |

都市の規模別の公表値は推計に使っていません。規模別の比較は、市区町村の推計を人口で重み付けして平均した値で行いました。小さな市町村 1 つずつの差は、公表値が無いため確かめていません。

出典: 総務省統計局「家計調査」「社会・人口統計体系」「令和2年国勢調査」を Queria が加工して作成。

## English

Annual expenditure per household on 677 items of the Family Income and Expenditure Survey (such as bread, gasoline, kerosene, and rail commuter passes), by municipality. It covers households of two or more persons. Amounts are averages for 2021 to 2025. Each row is one municipality × item. All values are estimates.

The survey publishes city values only for 52 cities: the prefectural capitals and the designated cities (all special wards together for Tokyo). This table estimates the other municipalities from these 52 cities.

Method:
1. For each item, the differences from the national average in the 52 cities are multiplied by weights and added up to give the difference for the municipality. Weights are larger for cities that are close and that have a similar taxable income per taxpayer and share of people aged 65 and over (Gaussian process regression)
2. The same amount is added to or subtracted from each item so that the population-weighted average matches the published national value. Values below 0 yen are set to 0

Use and limits:
- The classification is nested. Rows with `item_level` 1 and `item_code` from 010000000 to 100000000 are the 10 major items, and 001100000 is total consumption expenditure. Do not add rows of different levels. Use `parent_item_code` to go down the levels
- One-person households are not included. To get the total amount for a municipality, multiply by the number of households of two or more persons
- Differences between municipalities come only from location, income, and age structure. Local products and the presence of shops are not reflected
- The survey is a sample survey with about 100 households in each city. Items with little spending keep the sampling error of the source
- Municipalities whose income or share of people aged 65 and over is outside the range of the 52 cities are calculated with the value at the end of the range. High-income wards of Tokyo have almost the same values
- Values for the 52 cities are also estimates and do not match the published values. The published values are in `e_stat.household.expenditure_by_item`
- Designated cities have one row per city, and Tokyo has a row for each special ward

Accuracy: the sum of the absolute differences from the published values, divided by total expenditure. Smaller is closer. Detailed items are the 500 items at the lowest level.

| | National average as it is | This table |
| --- | --- | --- |
| Hiding each of the 52 cities in turn, 10 major items | 9.4% | 6.6% |
| Hiding each of the 52 cities in turn, detailed items | 21.5% | 16.6% |
| Average of large cities (designated cities and special wards), detailed items | 14.6% | 4.4% |
| Average of medium cities (150,000 or more), detailed items | 3.7% | 3.6% |
| Average of small cities A (50,000 to 149,999), detailed items | 8.2% | 4.7% |
| Average of small cities B, towns, and villages (under 50,000), detailed items | 21.0% | 9.2% |

The published values by city size are not used in the estimates. They were compared with population-weighted averages of the estimates. The difference for each small municipality could not be checked because there are no published values.

Source: Processed by Queria from the "Family Income and Expenditure Survey", the "System of Social and Demographic Statistics", and the "2020 Population Census" (Statistics Bureau).
