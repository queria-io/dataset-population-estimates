---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: buildings.population_share_by_age
title:
  ja: 建物の区分別 男女・年齢 5 歳階級の人口の割合（推計）
  en: Estimated population shares by sex and 5-year age group for each building group
description:
  ja: '町丁・字等（国勢調査の小地域）と建物の区分（building_group）ごとに、そこに住む人の男女・年齢 5 歳階級（0〜4 歳から 70〜74 歳、75
    歳以上）の割合を推計したテーブルです。


    - buildings.population_by_building と year・key_code・building_group で結合し、population_exact
    に share を掛けると、建物ごとの男女・5 歳階級別人口になります

    - 同じ町丁・字等の同じ区分の建物は、どれも同じ割合です

    - 75 歳以上は国勢調査の町丁・字等の表が 1 つの階級なので分けられません


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Estimated shares of the population by sex and 5-year age group (0-4 to 70-74,
    and 75 and over) for each town and block area (small area of the Population Census)
    and building group (building_group).


    - Join with buildings.population_by_building on year, key_code and building_group,
    and multiply population_exact by share to get the population by sex and 5-year
    age group of each building

    - Buildings of the same group in the same area have the same shares

    - 75 and over cannot be divided because the census small area table has a single
    class for it


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- year
- key_code
- building_group
- sex_code
- age_from
topics:
- 建物
- 人口
- 年齢
- 男女
- 町丁目
- 推計
columns:
- name: year
  title:
    ja: 国勢調査の年
    en: Census year
  description:
    ja: 割合の元にした国勢調査の年。buildings.population_by_building の year と結合する
    en: Year of the Population Census used for the shares. Joins with year of buildings.population_by_building
- name: key_code
  title:
    ja: 小地域コード
    en: Small area code
  description:
    ja: e_stat の boundary.small_area_boundaries の key_code と同じ
    en: Same as key_code of boundary.small_area_boundaries in e_stat
  entity: jp.small_area
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
  entity: jp.city
- name: building_group
  title:
    ja: 年齢の構成を分ける建物の区分
    en: Building category used to split age composition
  description:
    ja: detached_new（2005 年以降に建った一戸建）、detached_old（1980 年以前に建った一戸建）、detached（それ以外と建築年不明の一戸建）、apartment_1_2（1〜2
      階の共同住宅）、apartment_3_over（3 階以上の共同住宅）、other（それ以外の建物）
    en: detached_new (detached houses built in 2005 or later), detached_old (detached
      houses built in 1980 or earlier), detached (other detached houses and those
      with unknown construction year), apartment_1_2 (apartment buildings of 1-2 floors),
      apartment_3_over (apartment buildings of 3 floors or more), other (other buildings)
  dimension: categorical
- name: sex_code
  title:
    ja: 男女コード
    en: Sex code
  description:
    ja: ISO 5218 の 1（男）・2（女）
    en: 1 (male) and 2 (female) of ISO 5218
  dimension: categorical
- name: sex
  title:
    ja: 男女
    en: Sex
  dimension: categorical
- name: age_class
  title:
    ja: 年齢 5 歳階級
    en: Age in 5-year groups
  description:
    ja: 0~4歳 から 70~74歳 までと 75歳~
    en: Ages 0-4 to 70-74, and 75 and over
  dimension: categorical
- name: age_from
  title:
    ja: 階級の下限（歳）
    en: Lower limit of class (age)
- name: age_to
  title:
    ja: 階級の上限（歳、その歳を含む）
    en: Upper limit of class (age, inclusive)
  description:
    ja: 75歳~ は NULL
    en: NULL for 75 and over
- name: share
  title:
    ja: 人口の割合
    en: Population share
  description:
    ja: 町丁・字等の建物の区分の人口に対する割合。区分ごとに足すと 1
    en: Ratio to the population by building category of the town and block area. Sums
      to 1 for each category
---
# 建物の区分別 男女・年齢 5 歳階級の人口の割合（推計）

町丁・字等（国勢調査の小地域）と建物の区分（building_group）ごとに、そこに住む人の男女・年齢 5 歳階級（0〜4 歳から 70〜74 歳、75 歳以上）の割合を推計したテーブルです。buildings.population_by_building と key_code・building_group で結合し、population_exact に share を掛けると、建物ごとの男女・5 歳階級別人口になります。

区分は、一戸建を建築年で 3 つ（2005 年以降・1980 年以前・それ以外と建築年不明）、共同住宅を 2 つ（1〜2 階・3 階以上）、それ以外の建物を 1 つにした 6 つです。町丁・字等の男女・5 歳階級別人口（令和2年・令和7年国勢調査、year ごと）を、町丁・字等の区分ごとの人口（buildings.population_by_building の合計）に分けます。区分ごとの年齢の構成の目安（全国で 1 つ）から始め、町丁・字等ごとに、男女・年齢別の人口と区分ごとの人口の両方に合うように交互に合わせます（反復比例調整、4 回）。全国の目安を合わせた結果から作り直し、これを 3 回繰り返します。

町丁・字等の区分の人口に share を掛けて足すと、国勢調査の男女・5 歳階級別人口の割合（年齢不詳を除く）で町丁・字等の人口を分けた値に一致します。年齢の内訳が無い町丁・字等は市区町村の割合を使います。

推計の限界:
- 同じ町丁・字等の同じ区分の建物は、どれも同じ割合です
- 75 歳以上は国勢調査の町丁・字等の表が 1 つの階級なので分けられません
- 250m メッシュの公表値は 15 歳未満・15〜64 歳・65 歳以上・75 歳以上と男女しか無いので、5 歳ごとの精度は測れていません。測った精度は buildings.population_by_building の説明にあります
