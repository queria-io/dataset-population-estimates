---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: future_population.population_by_small_area
title:
  ja: 町丁・字等別の将来推計人口（推計）
  en: Estimated future population by town and block area
description:
  ja: '町丁・字等ごとの、2025〜2050 年（5 年ごと）の人口と年齢区分別の人口の推計です。1 行が 1 つの町丁・字等と 1 つの年です。


    - 町丁の中の人の動き（転入・転出・死亡）は、市区町村の同じ年齢の人と同じだと仮定します。新しい住宅地の開発や、施設の開所・閉所は入りません

    - 300 人未満の町丁・字等の値は、単独で使わず、周りの町丁・字等と合計して使ってください

    - 国勢調査で秘匿の町丁・字等は 2020 年の人口が 0 なので、将来も 0 になります。その人口は合算先の町丁・字等に入ります


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Estimates of the population and the population by age group of each town and
    block area, for 2025 to 2050 at 5-year intervals. Each row is one town and block
    area in one year.


    - Movement of people within a town (moving in, moving out, deaths) is assumed
    to be the same as for people of the same age in the municipality. Development
    of new residential areas and the opening or closing of facilities are not included

    - Do not use the value of an area with fewer than 300 people on its own; add it
    to the surrounding areas

    - A town and block area whose census figures are suppressed has a population of
    0 in 2020, so it stays 0 in the future. Its population is included in the town
    and block area it was merged into


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- key_code
- year
topics:
- 推計
- 将来推計人口
- 人口
- 町丁目
- 小地域
- 商圏分析
columns:
- name: key_code
  title:
    ja: 町丁・字等コード
    en: Town and block area code
  description:
    ja: e_stat の境界データ boundary.small_area_boundaries の key_code と同じ体系
    en: Same code system as key_code of the e_stat boundary data boundary.small_area_boundaries
  entity: jp.small_area
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
  description:
    ja: 政令指定都市は区のコード
    en: Ward codes for designated cities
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
    ja: 町丁・字等名
    en: Town and block area name
- name: year
  title:
    ja: 年
    en: Year
- name: population
  title:
    ja: 人口（人、推計）
    en: Population (persons, estimate)
  description:
    ja: 小数第1位に丸めた値。合計するときは population_exact を使う。年をまたいで足さない
    en: Value rounded to 1 decimal place. Use population_exact for sums. Do not add
      across years
- name: population_exact
  title:
    ja: 人口（丸める前、推計）
    en: Population (before rounding, estimate)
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
- name: population_2020
  title:
    ja: 2020年の人口（人）
    en: Population in 2020 (persons)
  description:
    ja: 令和2年国勢調査。境界データの人口
    en: 2020 (Reiwa 2) Population Census. Population in the boundary data
metrics:
- name: population
  agg: sum
  expr: population
- name: population_exact
  agg: sum
  expr: population_exact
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
# 町丁・字等別の将来推計人口（推計）

町丁・字等ごとの、2025〜2050 年（5 年ごと）の人口と年齢区分別の人口の推計です。1 行が 1 つの町丁・字等と 1 つの年です。

町丁・字等の 2020 年の男女・5 歳階級別の人口（令和2年国勢調査）を、同じ市区町村の同じ生まれ年の人と同じ率で 5 年ずつ進めます。率は、国立社会保障・人口問題研究所の日本の地域別将来推計人口（令和5年推計、ipss.regional_projection.population_by_city）から取ります。

  人口(町丁, 年, 階級) = 人口(町丁, 2020, 5年×k 若い階級) × 推計(市区町村, 年, 階級) ÷ 推計(市区町村, 2020, 5年×k 若い階級)

2020 年より後に生まれた世代は、市区町村の推計を町丁の 20〜39 歳の女性の人口に比例して配分します。2020 年に市区町村でその世代が 0 人のとき（小さな村で転入を見込む世代など）は、町丁の人口の割合で配分します。この計算では、高齢者の多い町丁は人口が早く減り、子育て世代の多い町丁は子どもが増えます。市区町村ごとに合計すると、元の将来推計人口に一致します。

精度: 推計に使っていない公表値と比べました。WAPE は誤差の絶対値の合計を、実際の人口の合計で割った値です。

市区町村の合計は、令和7年国勢調査の人口と比べました。10 年先は、社人研の平成30年推計の 2025 年の値で測りました。「据え置き」は起点の年の人口のままにした場合です。輪島市と珠洲市は、令和6年能登半島地震より前に公表された推計を使っているので、2025 年の推計が実際より 20% と 33% 多くなっています。

| 市区町村の総人口 | 市区町村 | 推計の WAPE | 据え置きの WAPE | 誤差が 5% 以内の市区町村 |
|---|---|---|---|---|
| 5 年先（2020 → 2025 年） | 1,878 | 1.23% | 3.77% | 95.2% |
| 10 年先（2015 → 2025 年） | 1,791 | 2.70% | 6.90% | 80.9% |

町丁・字等は、同じ手法で平成27年国勢調査から 2020 年を推計し、令和2年国勢調査と比べました。市区町村の総人口は社人研の平成30年推計に合わせました。両年でコードが同じで秘匿・合算の無い 190,264 町丁・字等（1,786 市区町村、福島県を除く）での結果です。「一律」は、市区町村の増減率を全町丁に同じだけ掛けた場合です。

| 町丁・字等、5 年先（2015 → 2020 年） | 推計の WAPE | 一律の WAPE | 据え置きの WAPE |
|---|---|---|---|
| 総人口 | 6.40% | 6.70% | 7.50% |
| 起点の人口が 100 人未満 | 16.60% | 17.22% | 19.63% |
| 100 人以上 300 人未満 | 9.76% | 10.17% | 12.12% |
| 300 人以上 1,000 人未満 | 7.10% | 7.41% | 8.41% |
| 1,000 人以上 3,000 人未満 | 5.65% | 5.90% | 6.43% |
| 3,000 人以上 | 4.86% | 5.15% | 5.59% |
| 15 歳未満の人口 | 16.43% | 18.32% | 19.20% |
| 15〜64 歳の人口 | 7.88% | 9.23% | 10.31% |
| 65 歳以上の人口 | 6.35% | 10.88% | 9.86% |
| 75 歳以上の人口 | 9.01% | 17.87% | 17.29% |

市区町村の合計と、町丁の年齢構成の変化はよく合います。町丁の総人口の増減はあまり当たらず、増減率の相関は 0.28 です（2015 年に 100 人以上の町丁・字等）。300 人未満の町丁・字等の値は、単独で使わず、周りの町丁・字等と合計して使ってください。生まれ年ごとに進める率は、平成30年推計の年齢別の値の代わりに国勢調査の実際の値から作りました（総人口は市区町村の率、年齢別は全国の率）。総人口は全国の率で作っても 6.39% です。

町丁・字等の 10 年先（2015 → 2025 年）は、町丁別の住民基本台帳の増減から推計した人口（current_population.population_by_small_area）と比べ、31,393 町丁・字等で WAPE 9.43%（一律 9.64%、据え置き 10.21%）でした。2030 年以降の値は、比べる公表値がまだありません。

推計の限界:
- 町丁の中の人の動き（転入・転出・死亡）は、市区町村の同じ年齢の人と同じだと仮定します。新しい住宅地の開発や、施設の開所・閉所は入りません
- 町丁の 2020 年の人口は、境界データの人口です。男女・年齢の割合は国勢調査の小地域集計から取り、市区町村の合計が推計の 2020 年の男女・年齢別の人口に合うように、市区町村の中で男女・年齢ごとに同じ倍率で補正します（推計は年齢「不詳」を年齢ごとに割り振っているためです）。75 歳以上は 1 つの階級として進めます
- 国勢調査の年齢の内訳が無い町丁・字等は、市区町村の割合を使います
- 政令指定都市は区ごとに進めます
- 国勢調査で秘匿の町丁・字等は 2020 年の人口が 0 なので、将来も 0 になります。その人口は合算先の町丁・字等に入ります
- 福島県の浜通りの 13 市町村（いわき市・相馬市・南相馬市・広野町・楢葉町・富岡町・川内村・大熊町・双葉町・浪江町・葛尾村・新地町・飯舘村）は、元の将来推計人口が 13 市町村をまとめて推計しているので、13 市町村とも同じ率を使います
