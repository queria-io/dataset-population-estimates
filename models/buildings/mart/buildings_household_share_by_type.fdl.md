---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: buildings.household_share_by_type
title:
  ja: 建物の区分別 世帯の型の割合（推計）
  en: Estimated shares of household types for each building group
description:
  ja: '町丁・字等（国勢調査の小地域）と建物の区分（building_group）ごとに、そこに住む世帯の型の割合を推計したテーブルです。


    - buildings.population_by_building と year・key_code・building_group で結合し、households_exact
    に share を掛けると、建物ごとの世帯の型別の世帯数になります

    - 同じ町丁・字等の同じ区分の建物は、どれも同じ割合です

    - 建物の世帯数は主世帯、割合のもとは一般世帯（間借りなどを含む）の内訳です


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Estimated shares of household types for each town and block area (small area
    of the Population Census) and building group (building_group).


    - Join with buildings.population_by_building on year, key_code and building_group,
    and multiply households_exact by share to get the number of households by type
    in each building

    - Buildings of the same group in the same area have the same shares

    - Households of buildings are primary households, while the shares come from private
    households (including lodgers)


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- year
- key_code
- building_group
- variable
- category
topics:
- 建物
- 世帯
- 家族類型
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
    ja: 世帯の構成を分ける建物の区分
    en: Building categories that divide household composition
  description:
    ja: detached_new（2005 年以降に建った一戸建）、detached_old（1980 年以前に建った一戸建）、detached（それ以外と建築年不明の一戸建）、apartment_1_2（1〜2
      階の共同住宅）、apartment_3_over（3 階以上の共同住宅）、other（それ以外の建物）
    en: detached_new (detached houses built in 2005 or later), detached_old (detached
      houses built in 1980 or earlier), detached (other detached houses and those
      with unknown construction year), apartment_1_2 (apartment buildings of 1-2 floors),
      apartment_3_over (apartment buildings of 3 floors or more), other (other buildings)
  dimension: categorical
- name: variable
  title:
    ja: 世帯の型
    en: Household type
  description: household_size・family_type・with_under_6・with_under_18・with_65_over
  dimension: categorical
- name: category
  title:
    ja: 世帯の型の区分
    en: Household type classification
  dimension: categorical
- name: share
  title:
    ja: 世帯数の割合
    en: Share of households
  description:
    ja: 町丁・字等の建物の区分の世帯数に対する割合。variable ごとに足すと 1
    en: Ratio to the number of households by building category of the town and block
      area. Sums to 1 for each variable
---
# 建物の区分別 世帯の型の割合（推計）

町丁・字等（国勢調査の小地域）と建物の区分（building_group）ごとに、そこに住む世帯の型の割合を推計したテーブルです。buildings.population_by_building と key_code・building_group で結合し、households_exact に share を掛けると、建物ごとの世帯の型別の世帯数になります。

世帯の型（variable）は次の 5 つで、それぞれ category の share を足すと 1 になります。
- household_size: 世帯人員（1・2・3・4・5・6_over）
- family_type: 家族類型（couple_only 夫婦のみ、couple_and_children 夫婦と子供、single_parent ひとり親と子供、other_relatives 核家族以外の親族のみ、non_relatives_and_one_person 非親族を含む世帯と単独世帯）
- with_under_6・with_under_18・with_65_over: 6 歳未満・18 歳未満・65 歳以上の世帯員のいる世帯（yes）といない世帯（no）

区分は buildings.population_share_by_age と同じ 6 つです。町丁・字等の世帯人員別・家族類型別の一般世帯数（令和2年・令和7年国勢調査、year ごと）を、町丁・字等の区分ごとの世帯数（buildings.population_by_building の合計）に分けます。区分ごとの構成の目安（全国で 1 つ）から始め、町丁・字等ごとに、世帯の型ごとの数と区分ごとの世帯数の両方に合うように交互に合わせます（反復比例調整、4 回）。全国の目安を合わせた結果から作り直し、これを 3 回繰り返します。世帯の型ごとに別々に分けるので、型どうしの組み合わせ（例: 65 歳以上の世帯員のいる 1 人世帯）は持っていません。内訳が無い町丁・字等は市区町村の割合を使います。

推計の限界:
- 同じ町丁・字等の同じ区分の建物は、どれも同じ割合です
- 建物の世帯数は主世帯、割合のもとは一般世帯（間借りなどを含む）の内訳です
- 精度は buildings.population_by_building の説明にあります
