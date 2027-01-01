---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: daytime.population_by_mesh_1km
title:
  ja: 1kmメッシュ別 昼間人口（推計）
  en: Estimated daytime population by 1 km mesh
description:
  ja: '1km メッシュ（3 次メッシュ）別の昼間人口・夜間人口・昼夜間人口比率です。昼間人口は推計値です。


    - 従業者数は平成28年の経済センサスで、A～R の全産業（S 公務を除く）です。官公庁が集まる所は小さく出ます

    - 通学による流入は、学校所在地別の在学者数が公的オープンデータに無いため、従業者数の分布で代用します

    - 買い物客・観光客は含みません（公表昼間人口も同じです）


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'The daytime population, nighttime population, and daytime-to-nighttime population
    ratio of each 1 km mesh (third-order mesh). The daytime population is an estimate.


    - The number of employees is from the 2016 Economic Census and covers all industries
    A to R (excluding S, public administration). Areas where government offices are
    concentrated come out small

    - Inflow for school attendance is approximated by the distribution of employees,
    because public open data has no number of students by school location

    - Shoppers and tourists are not included (the published daytime population does
    not include them either)


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- mesh_code
topics:
- 昼間人口
- 夜間人口
- メッシュ
- 推計
- GIS
columns:
- name: mesh_code
  title:
    ja: 3次メッシュコード（8桁）
    en: 3rd-level mesh code (8 digits)
  entity: jp.mesh
- name: city_code
  title:
    ja: 按分に使った市区町村コード（5桁）
    en: Municipality code used for apportionment (5 digits)
  description:
    ja: メッシュの中心点が入る市区町村。中心点がどの町丁・字等にも入らないメッシュ（離島・海上など）は NULL で、昼間人口 = 夜間人口になる
    en: Municipality containing the center point of the mesh. Meshes whose center
      point falls in no town and block area (remote islands, at sea, etc.) are NULL,
      and daytime population = nighttime population
  entity: jp.city
- name: nighttime_population
  title:
    ja: 夜間人口
    en: Nighttime population
  description:
    ja: 令和2年国勢調査の人口総数。推計ではない
    en: Total population from the 2020 (Reiwa 2) Population Census. Not an estimate
- name: daytime_population
  title:
    ja: 昼間人口（推計）
    en: Daytime population (estimated)
  description:
    ja: 整数に丸めた値。市区町村ごとに合計すると、丸めの分を除いて公表昼間人口に一致する
    en: Value rounded to an integer. Summed by municipality, matches the published
      daytime population except for rounding
- name: daytime_ratio
  title:
    ja: 昼夜間人口比率（％）
    en: Daytime-nighttime population ratio (%)
  description:
    ja: 昼間人口 ÷ 夜間人口 × 100。夜間人口が 0 のメッシュは NULL
    en: Daytime population ÷ nighttime population × 100. NULL for meshes with a nighttime
      population of 0
- name: daytime_night_diff
  title:
    ja: 昼夜間人口差
    en: Daytime-nighttime population difference
  description:
    ja: 昼間人口 − 夜間人口。正なら流入が多い
    en: Daytime population − nighttime population. Positive means a large inflow
- name: employees
  title:
    ja: 従業者数
    en: Number of persons employed
  description:
    ja: 平成28年経済センサス‐活動調査の A～R 全産業。推計ではない
    en: All industries A~R of the Heisei 28 Economic Census for Business Activity.
      Not an estimate
- name: establishments
  title:
    ja: 事業所数
    en: Number of establishments
  description:
    ja: 平成28年経済センサス‐活動調査の A～R 全産業。推計ではない
    en: All industries A~R of the Heisei 28 Economic Census for Business Activity.
      Not an estimate
- name: daytime_population_exact
  title:
    ja: 昼間人口（推計、丸める前）
    en: Daytime population (estimated, before rounding)
  description:
    ja: 丸める前の値。市区町村ごとに合計すると公表昼間人口にちょうど一致する
    en: Value before rounding. Summed by municipality, it exactly matches the published
      daytime population
- name: geometry
  title:
    ja: メッシュポリゴン
    en: Mesh polygon
  description: 'CRS: EPSG:4612'
metrics:
- name: nighttime_population
  agg: sum
  expr: nighttime_population
- name: daytime_population
  agg: sum
  expr: daytime_population
- name: employees
  agg: sum
  expr: employees
- name: establishments
  agg: sum
  expr: establishments
- name: daytime_population_exact
  agg: sum
  expr: daytime_population_exact
---
# 1kmメッシュ別 昼間人口（推計）

1km メッシュ（3 次メッシュ）別の昼間人口・夜間人口・昼夜間人口比率です。昼間人口は推計値です。

昼間人口は、市区町村より細かい単位では公表されていません。そこで、市区町村の公表値（令和2年国勢調査、社会・人口統計体系 A6101〜A6106）を「その場に残る人」と「そこで従業・通学する人」に分け、前者はメッシュの夜間人口の割合で、後者はメッシュの従業者数（平成28年経済センサス）の割合で、メッシュに配分します。配分は市区町村の中で正規化するので、市区町村ごとに合計すると公表昼間人口（A6107）に一致します。

市区町村をまたぐメッシュは、中心点がある市区町村に全体を割り当てます。

推計の限界:
- 従業者数は平成28年の経済センサスで、A～R の全産業（S 公務を除く）です。官公庁が集まる所は小さく出ます
- 通学による流入は、学校所在地別の在学者数が公的オープンデータに無いため、従業者数の分布で代用します
- 買い物客・観光客は含みません（公表昼間人口も同じです）

mesh_code は、e_stat の境界データ boundary.mesh_1km_boundaries と同じ体系です。
