---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: current_population.population_by_mesh_250m
title:
  ja: 250m メッシュ別の各年1月1日の人口（推計）
  en: Estimated population on January 1 of each year by 250 m mesh
description:
  ja: '250m メッシュごとの、2021 年から住民基本台帳の最新の年までの各年1月1日の人口と年齢区分別の人口の推計です。1 行が 1 つの 250m メッシュと
    1 つの年です。


    - 町丁・字等別の推計（current_population.population_by_small_area）を、町丁の中の建物の推計人口の割合でメッシュに配った値です

    - 町丁の中の人の分布は 2020 年のまま変わらないとみなします。同じ町丁の中で新しい住宅が建った場所の増加は、町丁の全体に配られます

    - 値は国勢調査の水準です。住民基本台帳の人数ではありません


    推計の手順と限界の全文は、このテーブルのガイドにあります。'
  en: 'Estimates of the population and the population by age group of each 250 m mesh
    on January 1 of each year, from 2021 to the latest year of the Basic Resident
    Register. Each row is one 250 m mesh in one year.


    - The estimates by town and block area (current_population.population_by_small_area)
    are distributed to meshes by the share of the estimated population of the buildings
    in each area

    - The distribution of people within an area is assumed to stay as it was in 2020.
    Growth from new housing in one part of an area is spread over the whole area

    - Values are at the census level. They are not Basic Resident Register counts


    The full method and limits are in the guide for this table.'
primary_key:
- mesh_code
- year
topics:
- 推計
- 人口
- 住民基本台帳
- メッシュ
- 商圏分析
columns:
- name: mesh_code
  title:
    ja: 250m メッシュコード
    en: 250m mesh code
  description: 4 分の 1 地域メッシュ（10 桁）。人口が 0 人のメッシュは行が無い
  entity: jp.mesh
- name: mesh_80km_code
  title:
    ja: 1 次メッシュコード
    en: 1st-level mesh code
  description: mesh_code の上 4 桁。範囲を絞ると速く読める
  entity: jp.mesh
- name: year
  title:
    ja: 年
    en: Year
- name: reference_date
  title:
    ja: 時点（各年1月1日）
    en: As of (January 1 of each year)
- name: population
  title:
    ja: 人口（人、推計）
    en: Population (persons, estimate)
  description: 年齢 3 区分の合計を小数第1位に丸めた値。年をまたいで足さない
- name: population_under_15
  title:
    ja: 15歳未満の人口（人、推計）
    en: Population under 15 (persons, estimate)
- name: population_15_64
  title:
    ja: 15〜64歳の人口（人、推計）
    en: Population aged 15-64 (persons, estimate)
- name: population_65_over
  title:
    ja: 65歳以上の人口（人、推計）
    en: Population aged 65 and over (persons, estimate)
- name: population_75_over
  title:
    ja: 75歳以上の人口（人、推計）
    en: Population aged 75 and over (persons, estimate)
  description:
    ja: population_65_over の内数
    en: Included in population_65_over
metrics:
- name: population
  agg: sum
  expr: population
- name: population_under_15
  agg: sum
  expr: population_under_15
- name: population_15_64
  agg: sum
  expr: population_15_64
- name: population_65_over
  agg: sum
  expr: population_65_over
- name: population_75_over
  agg: sum
  expr: population_75_over
---
# 250m メッシュ別の各年1月1日の人口（推計）

250m メッシュごとの、2021 年から住民基本台帳の最新の年までの各年1月1日の人口と年齢区分別の人口の推計です。1 行が 1 つの 250m メッシュと 1 つの年です。

町丁・字等別の各年の推計（current_population.population_by_small_area）を、建物ごとの推計人口（buildings.population_by_building、2020 年）の割合でメッシュに配ります。

1. 町丁・字等 × メッシュごとに、代表点がメッシュに入る建物の推計人口を、15 歳未満・15〜64 歳・65 歳以上・75 歳以上に分けて足し、町丁・字等の合計に対する割合を出します。ある年齢の人が建物の推計に 1 人もいない町丁・字等では、総数の割合を使います
2. 町丁・字等のその年の年齢別の人口に 1 の割合を掛け、メッシュごとに足します。総数は年齢 3 区分の合計です
3. 推計人口のある建物が無い町丁・字等（104 か所、約 2.3 万人）は、町丁・字等の中の 1 点のメッシュに全員を置きます

全国の合計は、小数第1位に丸める差を除いて、町丁・字等別の推計の合計と一致します。

推計の限界:
- 町丁の中の人の分布は 2020 年のまま変わらないとみなします。町丁・字等の合計は令和7年国勢調査にも合わせてありますが、同じ町丁の中で新しい住宅が建った場所の増加は町丁の全体に配られるので、開発のあった町丁では、メッシュの値が実際と大きくずれることがあります
- 町丁・字等別の推計と、建物ごとの推計の誤差を引き継ぎます。それぞれの精度は、2 つの表のガイドにあります
- 令和2年国勢調査より後の年は、比べられる 250m メッシュの公表値が無いので、メッシュの増減の精度は確かめていません。
- 値は国勢調査の水準で、住民基本台帳の人数ではありません

## English

Estimates of the population and the population by age group of each 250 m mesh on January 1 of each year, from 2021 to the latest year of the Basic Resident Register. Each row is one 250 m mesh in one year.

The estimates by town and block area for each year (current_population.population_by_small_area) are distributed to meshes by the share of the estimated population of buildings (buildings.population_by_building, 2020).

1. For each pair of area and mesh, the estimated population of the buildings whose representative point is in the mesh is summed for ages under 15, 15 to 64, 65 and over, and 75 and over, and divided by the total of the area. Where the building estimates have nobody of an age group in an area, the share of the total population is used
2. The population of the area by age group in the year is multiplied by the shares of step 1 and summed by mesh. The total is the sum of the three age groups
3. For areas with no building that has an estimated population (104 areas, about 23,000 people), everyone is placed in the mesh of one point inside the area

The national total matches the total of the estimates by town and block area, apart from rounding to one decimal place.

Limits of the estimate:
- The distribution of people within an area is assumed to stay as it was in 2020. The area totals are also fitted to the 2025 Population Census, but growth from new housing in one part of an area is spread over the whole area, so mesh values can be far off in areas with development
- The errors of the estimates by town and block area and of the building estimates carry over. Their accuracy is in the guides for those two tables
- There are no published 250 m mesh values to compare with for years after the 2020 Population Census, so the accuracy of the change by mesh has not been checked.
- Values are at the census level. They are not Basic Resident Register counts
