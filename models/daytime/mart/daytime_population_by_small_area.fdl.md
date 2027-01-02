---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: daytime.population_by_small_area
title:
  ja: 町丁・字等別 昼間人口（推計）
  en: Estimated daytime population by town and block area
description:
  ja: '町丁・字等（国勢調査の小地域）別の昼間人口・夜間人口・昼夜間人口比率です。昼間人口と従業者数は推計値です。


    - 働く人は産業別の従業者数で、15歳以上の通学する人は教育，学習支援業の従業者数で配ります

    - 政令指定都市の区で確かめた昼間人口の差は 4.7% です（夜間人口のままは 17.9%）。町丁・字等ごとの差は確かめていません

    - 買い物客・観光客は含みません（公表昼間人口も同じです）


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'The daytime population, nighttime population, and daytime-to-nighttime population
    ratio of each town and block area (small area of the national census). The daytime
    population and the number of employees are estimates.


    - Workers are distributed by employees of each industry, and students aged 15
    and over by employees of education and learning support

    - Checked with the wards of designated cities, the difference is 4.7% (17.9% with
    the nighttime population as it is). The difference for each area has not been
    checked

    - Shoppers and tourists are not included (the published daytime population does
    not include them either)


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- key_code
topics:
- 昼間人口
- 夜間人口
- 町丁目
- 小地域
- 推計
- 商圏分析
- GIS
columns:
- name: key_code
  title:
    ja: 小地域コード
    en: Small area code
  description:
    ja: 都道府県2桁 + 市区町村3桁 + 町丁・字等。e_stat の boundary.small_area_boundaries の key_code
      と同じ
    en: 2-digit prefecture + 3-digit municipality + town and block area. Same as key_code
      in boundary.small_area_boundaries of e_stat
  entity: jp.small_area
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
  entity: jp.city
- name: prefecture
  title:
    ja: 都道府県名
    en: Prefecture name
- name: city_and_county
  title:
    ja: 市区町村名
    en: Municipality name
- name: area_name
  title:
    ja: 町丁・字等の名称
    en: Town and block area name
- name: nighttime_population
  title:
    ja: 夜間人口
    en: Nighttime population
  description:
    ja: 令和2年国勢調査の小地域集計の人口。推計ではない。秘匿の町丁・字等は 0 で、その人数は合算先に入る
    en: Population from the small area tabulation of the 2020 (Reiwa 2) Population
      Census. Not an estimate. Suppressed town and block areas are 0, and their persons
      are included in the area they were combined into
- name: daytime_population
  title:
    ja: 昼間人口（推計）
    en: Daytime population (estimated)
  description:
    ja: 整数に丸めた値
    en: Value rounded to an integer
- name: daytime_ratio
  title:
    ja: 昼夜間人口比率（％）
    en: Daytime-nighttime population ratio (%)
  description:
    ja: 昼間人口 ÷ 夜間人口 × 100。夜間人口が 0 の町丁・字等は NULL
    en: Daytime population ÷ nighttime population × 100. NULL for town and block areas
      with a nighttime population of 0
- name: daytime_night_diff
  title:
    ja: 昼夜間人口差
    en: Daytime-nighttime population difference
  description:
    ja: 昼間人口 − 夜間人口。正なら流入が多い
    en: Daytime population − nighttime population. Positive means a large inflow
- name: employees
  title:
    ja: 従業者数（推計）
    en: Number of persons employed (estimated)
  description:
    ja: 令和3年経済センサスの町丁・大字別の従業者数（公務を含む）を、名前でつないだ値
    en: Employees by town in the 2021 Economic Census, including public administration,
      joined by name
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
    ja: 境界ポリゴン
    en: Boundary polygon
  description: 'CRS: EPSG:4612 (JGD2011)'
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
- name: daytime_population_exact
  agg: sum
  expr: daytime_population_exact
---
# 町丁・字等別 昼間人口（推計）

町丁・字等（国勢調査の小地域）別の昼間人口・夜間人口・昼夜間人口比率・従業者数です。昼間人口と従業者数は推計値です。男女・年齢別の昼間人口は `daytime.population_by_age_and_small_area` にあります。

作り方: 市区町村 × 男女 × 年齢階級の公表昼間人口（令和2年国勢調査）を 3 つに分けて、町丁・字等に配ります。
1. そこで働く人は、産業大分類ごとに、町丁・字等の従業者数（令和3年経済センサス‐活動調査）の割合で配ります
2. そこに通学する人は、15歳未満は町丁・字等の15歳未満の夜間人口、15歳以上は教育，学習支援業の従業者数の割合で配ります
3. それ以外の人は、町丁・字等の男女・年齢階級別の夜間人口の割合で配ります

経済センサスの町丁・大字と国勢調査の町丁・字等は、市区町村の中で名前で照合します。従業者数の 95% を照合できます。大字が複数の字に分かれるときは、1km メッシュの従業者数（平成28年経済センサス）を面積で配った値の割合で分けます。照合できない 5% は、市区町村の中の照合できなかった町丁・字等に同じ割合で配ります。

市区町村ごとに合計すると公表昼間人口に一致します。

推計の限界:
- 名前を照合できない所が多い京都市（従業者の約 8 割）などでは、1km メッシュの従業者数に近い分布になり、工場や大学のように一か所に集まる所は周りに平均されます
- 高校生と大学生は、学校の生徒数ではなく教育，学習支援業の従業者数で配ります。学習塾の多い所は大きく、学校は小さく出ることがあります
- 2020 年の人口を 2021 年の従業者の分布で配るので、その間に移転した事業所はずれます
- 買い物客・観光客は含みません（公表昼間人口も同じです）

精度: 政令指定都市 20 市の 175 区で確かめました。市を 1 つとみなして市の公表値だけから町丁・字等に配り、区ごとに足して区の公表昼間人口と比べた差（WAPE）です。区の公表値は使っていません。

| | 夜間人口のまま | この表の方法 |
| --- | --- | --- |
| 昼間人口の総数 | 17.9% | 4.7% |
| 男女 × 年齢 5 区分 | 19.0% | 7.0% |

年齢別では、15〜24歳の差が 15.1% と大きく、15歳未満は 3.1% です。この表は区の公表値に合わせて作るので、区の合計は一致します。町丁・字等 1 つずつの差は、公表値が無いため確かめていません。

key_code は、e_stat の境界データ small_area_boundaries・国勢調査の小地域集計の key_code と同じ体系です。9 桁（字）と 11 桁（丁目）の両方を持ち、1 つの地点はどちらか一方にだけ入ります。

出典: 総務省統計局「令和2年国勢調査」、総務省・経済産業省「令和3年経済センサス‐活動調査」「平成28年経済センサス‐活動調査」を Queria が加工して作成。

## English

Daytime population, nighttime population, daytime-to-nighttime ratio, and employees of each town and block area (small area of the census). The daytime population and the number of employees are estimates. Values by sex and age are in `daytime.population_by_age_and_small_area`.

Method: the published daytime population by municipality, sex, and age group (2020 Population Census) is split into three parts and distributed to town and block areas.
1. People who work there are distributed by the number of employees of each major industry group in the town and block area (2021 Economic Census for Business Activity)
2. People who go to school there are distributed by the nighttime population under 15 for ages under 15, and by the employees of education and learning support for ages 15 and over
3. Everyone else is distributed by the nighttime population of the same sex and age group

Towns in the Economic Census and town and block areas in the Population Census are joined by name within each municipality. 95% of employees are joined. When a town is divided into several areas, it is split by the employees of 1 km meshes (2016 Economic Census) allocated by area. The remaining 5% is distributed to the areas in the municipality that were not joined, in the same proportions.

The sums by municipality match the published daytime population.

Limits:
- Where many names cannot be joined, such as Kyoto City (about 80% of employees), the distribution is close to that of the 1 km meshes, and places where employees are concentrated in one spot, such as factories and universities, are averaged into the surrounding areas
- High school and university students are distributed by the employees of education and learning support, not by the number of students. Areas with many cram schools can come out large and schools small
- The 2020 population is distributed by the 2021 employees, so establishments that moved in between are off
- Shoppers and tourists are not included (the published daytime population does not include them either)

Accuracy: checked with the 175 wards of the 20 designated cities. Each city was treated as one unit, only the published values of the city were distributed to town and block areas, and the sums by ward were compared with the published daytime population of the wards (WAPE). The published values of the wards were not used.

| | Nighttime population as it is | Method of this table |
| --- | --- | --- |
| Total daytime population | 17.9% | 4.7% |
| Sex × five age groups | 19.0% | 7.0% |

By age, the difference is large for ages 15 to 24 (15.1%) and 3.1% for under 15. This table is built from the published values of the wards, so the sums by ward match. The difference for each town and block area could not be checked because there are no published values.

key_code is the same as key_code in small_area_boundaries of e_stat and in the small area tabulation of the census. There are both 9-digit and 11-digit codes, and each place is in only one of them.

Source: Processed by Queria from the "2020 Population Census" (Statistics Bureau), and the "Economic Census for Business Activity" of 2021 and 2016 (Ministry of Internal Affairs and Communications and Ministry of Economy, Trade and Industry).
