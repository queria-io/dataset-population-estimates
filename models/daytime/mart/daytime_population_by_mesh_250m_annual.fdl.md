---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: daytime.population_by_mesh_250m_annual
title:
  ja: 250m メッシュ別 各年1月1日の昼間人口（推計）
  en: Estimated daytime population on January 1 of each year by 250 m mesh
description:
  ja: '250m メッシュごとの、各年1月1日の昼間人口と夜間人口です。2021 年から毎年の値を持つ推計値です。1 行が 1 つの 250m メッシュと 1
    つの年です。


    - 町丁・字等別の昼間人口（population_by_small_area_annual）を、日中も残る人は建物ごとの推計人口、働く・学ぶために集まる人は住宅以外の建物の床面積などの割合でメッシュに分けます

    - 分け方を従業者数で確かめると、500m メッシュの公表値との差は 30% です。1 つのメッシュの値は目安とし、いくつかのメッシュを足して使ってください

    - 町丁の中の分布は毎年同じとみなします。買い物客・観光客は含みません


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Daytime and nighttime population of each 250 m mesh on January 1 of each year.
    These are estimates for every year from 2021. Each row is one 250 m mesh in one
    year.


    - The daytime population by town and block area (population_by_small_area_annual)
    is divided among meshes. People who stay in the area are divided by the estimated
    population of buildings, and people who gather to work or study mainly by the
    floor area of non-residential buildings

    - When the division is checked with the number of employees, the difference from
    the published values by 500 m mesh is 30%. Treat the value of a single mesh as
    a rough guide and add up several meshes

    - The distribution within each area is assumed to be the same every year. Shoppers
    and tourists are not included


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- mesh_code
- year
topics:
- 昼間人口
- 夜間人口
- メッシュ
- 推計
- 商圏分析
- GIS
temporal_coverage:
  start: '2021'
  end: '2026'
columns:
- name: mesh_code
  title:
    ja: 250m メッシュコード
    en: 250 m mesh code
  description:
    ja: 4 分の 1 地域メッシュ（10 桁）。昼間人口も夜間人口も 0 人のメッシュは行が無い
    en: Quarter grid square (10 digits). Meshes with no daytime and no nighttime population
      have no row
  entity: jp.mesh
- name: mesh_80km_code
  title:
    ja: 1 次メッシュコード
    en: 1st-level mesh code
  description:
    ja: mesh_code の上 4 桁。範囲を絞ると速く読める
    en: First four digits of mesh_code. Filtering by it makes reads faster
- name: year
  title:
    ja: 年
    en: Year
- name: reference_date
  title:
    ja: 基準日
    en: Reference date
  description:
    ja: 各年の1月1日
    en: January 1 of each year
- name: nighttime_population
  title:
    ja: 夜間人口（推計）
    en: Nighttime population (estimated)
  description:
    ja: current_population.population_by_mesh_250m の人口
    en: Population in current_population.population_by_mesh_250m
- name: daytime_population
  title:
    ja: 昼間人口（推計）
    en: Daytime population (estimated)
  description:
    ja: 小数第1位に丸めた値。年をまたいで足さない
    en: Value rounded to one decimal place. Do not add across years
metrics:
- name: nighttime_population
  agg: sum
  expr: nighttime_population
- name: daytime_population
  agg: sum
  expr: daytime_population
---
# 250m メッシュ別の各年1月1日の昼間人口（推計）

2021 年から毎年1月1日の、250m メッシュ別の昼間人口と夜間人口の推計です。

## 作り方

1. daytime.population_by_small_area_annual の昼間人口を、日中も町丁・字等に残る人と、働く・学ぶために集まる人に分けます
2. 日中も残る人は、町丁・字等の中の建物ごとの推計人口（2020 年）の割合でメッシュに分けます
3. 働く・学ぶために集まる人は、町丁・字等の中の仕事や学校の建物の割合でメッシュに分けます
    - PLATEAU の建物は、住宅と共同住宅を除いた用途、店舗などとの併用住宅、用途の分からない建物の延床面積を数えます
    - PLATEAU に無い地理院の建物は用途が分からないので、床面積から住宅らしさの分を引いて数えます
    - 1km メッシュの従業者数（平成28年経済センサス）と、町丁・字等の従業者数（令和3年経済センサス）の両方に近づくよう、割合を 3 回合わせ直します
4. 2 と 3 をメッシュごとに足します

夜間人口は current_population.population_by_mesh_250m の人口です。全国の昼間人口の合計は、丸めの分を除いて町丁・字等別の合計と一致します。

## 精度

昼間人口のメッシュ別の公表値は無いので、3 の割合で従業者数を分け、500m メッシュ別の従業者数の公表値（平成28年経済センサス）と比べました。500m メッシュの値は計算に使っていません。東京・大阪・名古屋・札幌・仙台・福岡などを含む 10 の 1 次メッシュ（約 80km 四方）の結果です。差は、メッシュごとの差の絶対値の合計を、公表値の合計で割った値です。

| 町丁・字等の従業者数の分け方 | 差 | 相関 |
|---|---|---|
| この推計 | 30.5% | 0.965 |
| 住宅以外の床面積だけ（1km メッシュを使わない） | 35.3% | 0.955 |
| すべての建物の床面積 | 38.1% | 0.950 |
| 建物の棟数 | 47.0% | 0.925 |

町丁・字等の従業者数は 2021 年、比べた公表値は 2016 年なので、差にはこの 5 年の変化も含まれます。250m メッシュごとの差は、比べられる公表値が無いので確かめていません。500m メッシュより大きくなります。

## 限界

- 1 つのメッシュの値は目安です。商圏などの集計では、いくつかのメッシュを足して使ってください
- 町丁・字等の中の分布は毎年同じとみなします。新しいオフィスビルや学校ができた場所の増加は反映しません
- 建物の床面積あたりの人数は、オフィス・工場・倉庫などで同じとみなします。大きな工場や倉庫のあるメッシュは多めに、オフィスの多いメッシュは少なめに出ることがあります
- 学校に通う人も、同じ町丁・字等の仕事の建物と同じ割合で分けます
- 買い物客・観光客は含みません（公表昼間人口も同じです）
- 1km メッシュ別の daytime.population_by_mesh_1km は 2020 年の値を別の方法で作ったもので、この表の合計とは一致しません
