---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: buildings.population_by_small_area
title:
  ja: 町丁・字等別 建物の種類別 世帯数・人口（建物ごとの推計の集計）
  en: Households and population by small area and building class (aggregated building
    estimates)
description:
  ja: '建物ごとの推計を、国勢調査の年 × 町丁・字等 × 建物の種類（building_class）で足したテーブルです。町丁・字等は令和2年の境界です。


    - 年をまたいで足さないでください。year で 1 つの年に絞ってから集計します

    - year・city_code の順に並んでいるので、1 つの市区町村だけを少ない読み取りで取れます

    - 合計は buildings.population_by_building で NULL にした建物も含めた値です。ただし、NULL にした建物が 1 棟だけ入る行は差し引きでその値が出るので、人数の列を
    NULL にしています（suppressed が true）。町丁・字等の中で NULL の行が 1 つだけになるときは、もう 1 行 NULL にします'
  en: 'Sums of the building estimates by Population Census year, town and block area
    (2020 boundaries) and building class (building_class).


    - Do not sum across years; filter year to one year before aggregating

    - Rows are sorted by year and city_code, so one municipality can be read with
    few reads

    - Sums include the buildings that are NULL in buildings.population_by_building.
    A row that contains only one such building would reveal it by subtraction, so
    its count columns are NULL (suppressed is true). When only one row in a small
    area would be NULL, one more row is made NULL'
primary_key:
- year
- key_code
- building_class
topics:
- 建物
- 人口
- 世帯
- 町丁目
- 推計
columns:
- name: year
  title:
    ja: 国勢調査の年
    en: Census year
  description:
    ja: 2020 年（令和2年）と 2025 年（令和7年）
    en: 2020 and 2025
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
  description:
    ja: key_code の先頭 5 桁。政令指定都市は区
    en: First 5 digits of key_code. Wards for designated cities
  entity: jp.city
- name: key_code
  title:
    ja: 小地域コード
    en: Small area code
  description:
    ja: e_stat の boundary.small_area_boundaries の key_code と同じ
    en: Same as key_code in boundary.small_area_boundaries of e_stat
  entity: jp.small_area
- name: city_and_county
  title:
    ja: 市区町村名
    en: Municipality name
- name: area_name
  title:
    ja: 町丁・字等名
    en: Small area name
- name: building_class
  title:
    ja: 建物の種類
    en: Building class
  description:
    ja: buildings.population_by_building の building_class と同じ
    en: Same as building_class in buildings.population_by_building
- name: buildings
  title:
    ja: 建物の数
    en: Buildings
  description:
    ja: 世帯か人口が配られた建物の数
    en: Number of buildings that received households or population
- name: populated_buildings
  title:
    ja: 人口が配られた建物の数
    en: Buildings with population
- name: suppressed_buildings
  title:
    ja: 人数を隠した建物の数
    en: Suppressed buildings
  description:
    ja: buildings.population_by_building で suppressed が true の建物の数
    en: Number of buildings with suppressed set to true in buildings.population_by_building
- name: households
  title:
    ja: 世帯数
    en: Households
  description:
    ja: 主世帯数の推計
    en: Estimated households living in housing
- name: population
  title:
    ja: 人口
    en: Population
- name: population_under_15
  title:
    ja: 15 歳未満人口
    en: Population under 15
- name: population_15_64
  title:
    ja: 15〜64 歳人口
    en: Population aged 15-64
- name: population_65_over
  title:
    ja: 65 歳以上人口
    en: Population aged 65 and over
- name: population_75_over
  title:
    ja: 75 歳以上人口
    en: Population aged 75 and over
  description:
    ja: population_65_over の内数
    en: Included in population_65_over
- name: suppressed
  title:
    ja: 人数を隠した行
    en: Suppressed
  description:
    ja: true の行は世帯数・人口・年齢別の列が NULL
    en: When true, the household, population and age columns are NULL
---
# 町丁・字等別 建物の種類別 世帯数・人口（建物ごとの推計の集計）

buildings.population_by_building を、国勢調査の年（2020 年・2025 年）× 町丁・字等 × 建物の種類（building_class）で足したテーブルです。町丁・字等の値を地図やグラフに出すときに、建物の表を読まずに済みます。

町丁・字等は令和2年の境界です。2025 年の値の移し方と推計の手順・精度は buildings.population_by_building の説明にあります。町丁・字等で建物の種類を足すと、人口は国勢調査の人口に、世帯数は住宅の建て方別の主世帯数の合計に一致します（建物の無い町丁・字等は行がありません）。
