---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: employment.employed_persons_by_income_and_city
title:
  ja: 市区町村別 所得階級別の有業者数（推計）
  en: Estimated employed persons by income class and municipality
description:
  ja: '仕事をしている人を、主な仕事からの年間の所得の 5 区分に分けた人数を、市区町村と男女ごとに持つテーブルです。2022 年 10 月 1 日現在の推計です。


    - 1 行が 1 つの市区町村 × 男女 × 所得階級です。男女計の行は無いので、合計は足して求めます

    - 世帯の年収ではなく、1 人の主な仕事の所得です。住んでいる市区町村で数え、足すと都道府県の公表値に一致します。所得が分からない人は含みません

    - 公表値のある 86 市で比べた差は 2.77%、都道府県の割合をそのまま使うと 4.09% です。ほかの市町村は確かめていません


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。


    出典: 総務省「令和4年就業構造基本調査」「令和2年国勢調査」、総務省統計局「社会・人口統計体系」を Queria が加工して作成。'
  en: 'Number of employed persons in five classes of annual income from the main job,
    by municipality and sex. These are estimates as of October 1, 2022.


    - Each row is one municipality × sex × income class. There are no rows for both
    sexes, so sum them

    - This is the income of a person from the main job, not household income. Persons
    are counted where they live, and values add up to the published values of the
    prefectures. Persons whose income is unknown are not included

    - The difference from published values in 86 cities is 2.77%, compared with 4.09%
    when prefecture shares are used as they are. Other municipalities could not be
    checked


    The full method, accuracy and limits are in the guide for this table.


    Source: Processed by Queria from the "2022 Employment Status Survey" and the "2020
    Population Census" (Ministry of Internal Affairs and Communications), and "System
    of Social and Demographic Statistics" (Statistics Bureau).'
primary_key:
- city_code
- sex_code
- income_class_code
topics:
- 所得
- 年収
- 有業者
- 就業構造基本調査
- 推計
temporal_coverage:
  start: '2022'
  end: '2022'
columns:
- name: city_code
  title:
    ja: 市区町村コード
    en: Municipality code
  description:
    ja: 標準地域コード5桁。政令指定都市は市、東京都は特別区
    en: Five-digit standard area code. Cities for designated cities, special wards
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
  description:
    ja: 町村は郡を含む
    en: Towns and villages include the county name
- name: sex_code
  title:
    ja: 男女コード
    en: Sex code
  description:
    ja: 1=男、2=女
    en: 1=male, 2=female
- name: sex
  title:
    ja: 男女
    en: Sex
- name: income_class_code
  title:
    ja: 所得階級コード
    en: Income class code
  description:
    ja: 1=300万円未満 から 5=1000万円以上 まで
    en: From 1=less than 3 million yen to 5=10 million yen or more
- name: income_class
  title:
    ja: 所得階級
    en: Income class
  description:
    ja: 主な仕事からの年間の収入・収益。税込み
    en: Annual income or profit from the main job, before tax
- name: income_lower
  title:
    ja: 階級の下限
    en: Lower bound of the class
  description:
    ja: 万円。この値を含む
    en: In units of 10,000 yen, inclusive
- name: income_upper
  title:
    ja: 階級の上限
    en: Upper bound of the class
  description:
    ja: 万円。この値を含まない。1000万円以上の階級は NULL
    en: In units of 10,000 yen, exclusive. NULL for the class of 10 million yen or
      more
- name: employed_persons
  title:
    ja: 推計の有業者数
    en: Estimated employed persons
  description:
    ja: 所得が分からない人を除く人数
    en: Number of persons, excluding those whose income is unknown
- name: share
  title:
    ja: 市区町村 × 男女の中での割合
    en: Share within the municipality and sex
  description:
    ja: 0〜1。5 区分を足すと 1
    en: 0 to 1. The five classes add up to 1
---
# 市区町村別 所得階級別の有業者数（推計）

仕事をしている人を、主な仕事からの年間の所得の 5 区分に分けた人数を、市区町村と男女ごとに持つテーブルです。2022 年 10 月 1 日現在の推計で、1 行が 1 つの市区町村 × 男女 × 所得階級です。

作り方:
1. 国勢調査の職業大分類別の就業者数（住んでいる市区町村で数える）に、全国の職業ごとの所得階級の割合を掛けて、職業の構成から見込まれる所得の割合を市区町村と都道府県で求めます。その比を都道府県の公表値の割合に掛けます
2. 納税義務者 1 人あたりの課税対象所得が都道府県より高い市区町村ほど、所得の高い階級の割合を増やします
3. 都道府県 × 男女 × 所得階級の公表値に合計が一致するように合わせます

使い方と限界:
- 世帯の年収ではなく、1 人の主な仕事の所得です。世帯の年収は `household_income.households_by_small_area` にあります
- 所得が分からない人と、仕事をしていない人は含みません
- 市区町村の有業者数は、都道府県の 2022 年の値を 2020 年国勢調査の就業者数で配ったものです
- 政令指定都市は市、東京都は特別区ごとの行です。国勢調査で就業者のいない福島県双葉町は行がありません
- 人数の少ない町村では、階級ごとの人数が数人のことがあります。割合の目安として使ってください

精度: 令和4年就業構造基本調査が公表している 86 市（東京都の特別区部を 1 つと数える）で、5 区分の割合を比べた差です。値は、公表値と違う階級に入れた人の割合です。この 86 市の公表値は推計に使っていません。課税対象所得の効き方は、2017 年の調査の市の値で決めました。

| | 都道府県の割合のまま | この表 |
| --- | --- | --- |
| 86 市 | 4.09% | 2.77% |
| うち有業者が 25 万人未満の 55 市 | 4.85% | 3.74% |

86 市のうち 70 市で、都道府県の割合のままより差が小さくなりました。それ以外の市町村と、特別区の 1 つずつは、公表値が無いため確かめていません。

出典: 総務省「令和4年就業構造基本調査」「令和2年国勢調査」、総務省統計局「社会・人口統計体系」を Queria が加工して作成。

## English

Number of employed persons in five classes of annual income from the main job, by municipality and sex. These are estimates as of October 1, 2022. Each row is one municipality × sex × income class.

Method:
1. The number of employed persons by major occupation group in the Population Census (counted by place of residence) is multiplied by the national share of income classes of each occupation. This gives the income shares expected from the occupation mix for each municipality and prefecture, and their ratio is applied to the published shares of the prefecture
2. The higher the taxable income per taxpayer is compared with the prefecture, the larger the shares of the high income classes become
3. The results are adjusted so that they add up to the published values by prefecture, sex, and income class

Use and limits:
- This is the income of a person from the main job, not household income. Household income is in `household_income.households_by_small_area`
- Persons whose income is unknown and persons without a job are not included
- The number of employed persons of each municipality is the 2022 value of the prefecture distributed by the 2020 census
- Designated cities have one row for the city, and Tokyo has rows for the special wards. Futaba Town in Fukushima, which had no employed residents in the census, has no rows
- In small towns and villages a class can have only a few persons. Use the values as a rough guide to the shares

Accuracy: shares of the five classes were compared with the values published for 86 cities by the 2022 Employment Status Survey (the special ward area counts as one). The value is the share of persons placed in a different class from the published one. The published values of these cities are not used in the estimates. The strength of the taxable income effect was set with the city values of the 2017 survey.

| | Prefecture shares as they are | This table |
| --- | --- | --- |
| 86 cities | 4.09% | 2.77% |
| 55 of them with fewer than 250,000 employed persons | 4.85% | 3.74% |

The difference was smaller than with the prefecture shares in 70 of the 86 cities. Other municipalities and the individual special wards could not be checked because there are no published values.

Source: Processed by Queria from the "2022 Employment Status Survey" and the "2020 Population Census" (Ministry of Internal Affairs and Communications), and "System of Social and Demographic Statistics" (Statistics Bureau).
