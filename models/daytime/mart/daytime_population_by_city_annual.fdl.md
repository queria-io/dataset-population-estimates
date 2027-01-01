---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: daytime.population_by_city_annual
title:
  ja: 市区町村別 各年1月1日の昼間人口（推計）
  en: Estimated daytime population on January 1 of each year by municipality
description:
  ja: '市区町村別の、各年1月1日の昼間人口・夜間人口・昼夜間人口比率です。2021 年から毎年の値を持つ推計値です。


    - 2020 年の国勢調査の昼間人口を、夜間人口の増減で進めます。通勤・通学の行き先の割合は 2020 年のままです

    - 同じ方法で 2015 年の国勢調査から 2020 年の昼間人口を計算すると、公表値との差は 1.17% でした（昼夜間人口比率を 2015 年のままにすると
    1.67%）

    - 2020 年より後の在宅勤務の広がり、事業所や学校の新設・移転は反映しません


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Daytime population, nighttime population, and daytime-to-nighttime population
    ratio of each municipality on January 1 of each year. These are estimates for
    every year from 2021.


    - The daytime population in the 2020 Population Census is carried forward by the
    change in nighttime population. The shares of commuting destinations are kept
    as of 2020

    - When the 2020 daytime population is calculated from the 2015 census with the
    same method, the difference from the published values is 1.17% (1.67% when the
    2015 daytime-to-nighttime ratio is kept)

    - The spread of remote work after 2020 and the opening or relocation of workplaces
    and schools are not reflected


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- city_code
- year
topics:
- 昼間人口
- 夜間人口
- 推計
- 商圏分析
temporal_coverage:
  start: '2021'
  end: '2026'
columns:
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
  description:
    ja: 令和2年国勢調査の市区町村。政令指定都市は区。浜松市は 2023 年までの 7 区
    en: Municipalities of the 2020 Population Census. Wards for designated cities.
      Hamamatsu City has the seven wards used until 2023
  entity: jp.city
- name: prefecture
  title:
    ja: 都道府県名
    en: Prefecture name
- name: city_and_county
  title:
    ja: 市区町村名
    en: Municipality name
- name: year
  title:
    ja: 年
    en: Year
  description:
    ja: reference_date の年
    en: Year of reference_date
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
    ja: current_population.population_by_small_area の人口の合計
    en: Sum of the population in current_population.population_by_small_area
- name: daytime_population
  title:
    ja: 昼間人口（推計）
    en: Daytime population (estimated)
  description:
    ja: 夜間人口 − 流出人口 + 流入人口
    en: Nighttime population − outflow + inflow
- name: daytime_ratio
  title:
    ja: 昼夜間人口比率（％）
    en: Daytime-to-nighttime population ratio (%)
  description:
    ja: 昼間人口 ÷ 夜間人口 × 100。夜間人口が 0 のときは NULL
    en: Daytime population ÷ nighttime population × 100. NULL when the nighttime population
      is 0
- name: outflow
  title:
    ja: 流出人口（推計）
    en: Outflow (estimated)
  description:
    ja: ほかの市区町村へ通勤・通学する人。同じ市のほかの区へ通う人を含む
    en: Residents commuting to other municipalities, including other wards of the
      same city
- name: inflow
  title:
    ja: 流入人口（推計）
    en: Inflow (estimated)
  description:
    ja: ほかの市区町村から通勤・通学してくる人。同じ市のほかの区から来る人を含む
    en: People commuting from other municipalities, including other wards of the same
      city
- name: daytime_population_2020
  title:
    ja: 2020年の昼間人口
    en: Daytime population in 2020
  description:
    ja: 令和2年国勢調査（2020 年 10 月 1 日）の公表値。推計ではない
    en: Published value of the 2020 Population Census (October 1, 2020). Not an estimate
---
# 市区町村別の各年1月1日の昼間人口（推計）

2021 年から毎年1月1日の、市区町村（政令指定都市は区）別の昼間人口の推計です。昼間人口の公表値は、5 年ごとの国勢調査にしかありません。このテーブルは、令和2年国勢調査の昼間人口を夜間人口の増減で進めて、間の年と後の年の値を求めます。

## 作り方

1. 夜間人口は current_population.population_by_small_area の人口を市区町村ごとに足した値です。令和2年と令和7年の国勢調査に合わせてあります
2. 流出人口（ほかの市区町村へ通勤・通学する人）は、2020 年の値に「その年の夜間人口 ÷ 2020 年の夜間人口」を掛けます
3. 流入人口（ほかの市区町村から来る人）は、2020 年の値に、流出人口の合計の増減率を掛けます。県内の行き来は都道府県ごとの合計、県外との行き来は全国の合計を使います
4. 昼間人口は「夜間人口 − 流出人口 + 流入人口」です

全国の昼間人口の合計は、夜間人口の合計と一致します。

## 精度

過去の国勢調査の昼間人口を同じ方法で計算し、公表値と比べました。計算する年の昼間人口は使わず、夜間人口は公表値を使っています。差は、市区町村ごとの差の絶対値の合計を、公表値の合計で割った値です。

| 計算 | 市区町村 | この方法 | 昼夜間人口比率をそのままにする | 昼間人口と夜間人口の差をそのままにする |
|---|---|---|---|---|
| 2010 年から 2015 年 | 1,881 | 1.10% | 1.59% | 1.25% |
| 2015 年から 2020 年 | 1,886 | 1.17% | 1.67% | 1.32% |

2015 年から 2020 年の計算で、市区町村ごとの差の中央値は 0.95%、95% の市区町村は 4.1% 以内でした。2021〜2026 年の値は、比べられる公表値がまだ無いので確かめていません。

産業別の従業者数の増減を流入人口に使う方法も試しましたが、誤差はほとんど変わらなかったため使っていません。

## 限界

- 2020 年より後の在宅勤務の広がりは反映しません。国勢調査の昼間人口も、ふだんの勤務先・通学先で数えるので、在宅勤務で出勤しない日があっても勤務先の人数に入ります
- 事業所や学校の新設・移転で、通勤・通学の行き先が変わった分は反映しません
- 買い物客・観光客は含みません（公表昼間人口も同じです）
- 災害で夜間人口が大きく変わった市区町村は、流出入も大きく変わっている可能性があり、誤差が大きくなります
