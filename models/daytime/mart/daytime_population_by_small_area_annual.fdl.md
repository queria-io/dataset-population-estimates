---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: daytime.population_by_small_area_annual
title:
  ja: 町丁・字等別 各年1月1日の昼間人口（推計）
  en: Estimated daytime population on January 1 of each year by town and block area
description:
  ja: '町丁・字等（国勢調査の小地域）別の、各年1月1日の昼間人口と夜間人口です。2021 年から毎年の値を持つ推計値です。


    - 日中も町丁に残る人は町丁の夜間人口の増減で、働く・学ぶために集まる人は市区町村の増減で、2020 年の値から進めます

    - 市区町村ごとの合計は population_by_city_annual と一致します

    - 町丁の中での事業所や学校の新設・移転は反映しません。町丁・字等ごとの差は確かめていません


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Daytime and nighttime population of each town and block area (small area of
    the census) on January 1 of each year. These are estimates for every year from
    2021.


    - People who stay in the area during the day are carried forward from 2020 by
    the change in the nighttime population of the area, and people who gather there
    to work or study by the change of the municipality

    - The totals for each municipality match population_by_city_annual

    - The opening or relocation of workplaces and schools in each area is not reflected.
    The difference for each area has not been checked


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- key_code
- year
topics:
- 昼間人口
- 夜間人口
- 町丁目
- 小地域
- 推計
- 商圏分析
temporal_coverage:
  start: '2021'
  end: '2026'
columns:
- name: key_code
  title:
    ja: 小地域コード
    en: Small area code
  description:
    ja: e_stat の boundary.small_area_boundaries の key_code と同じ
    en: Same as key_code in boundary.small_area_boundaries of e_stat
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
    ja: current_population.population_by_small_area の人口
    en: Population in current_population.population_by_small_area
- name: daytime_population
  title:
    ja: 昼間人口（推計）
    en: Daytime population (estimated)
  description:
    ja: 小数第1位に丸めた値
    en: Value rounded to one decimal place
---
# 町丁・字等別の各年1月1日の昼間人口（推計）

2021 年から毎年1月1日の、町丁・字等別の昼間人口の推計です。境界と名前は令和2年国勢調査のものです。

## 作り方

1. daytime.population_by_small_area の 2020 年の昼間人口を、日中も町丁に残る人（15 歳未満の人と、従業も通学もしていない人など）と、働く・学ぶために集まる人に分けます
2. 日中も残る人には、町丁・字等の「その年の夜間人口 ÷ 2020 年の夜間人口」を掛けます
3. 働く・学ぶために集まる人には、市区町村の中で働く・学ぶ人の増減率を掛けます。同じ市区町村の町丁・字等は同じ率です
4. 市区町村ごとに同じ倍率を掛けて、合計を daytime.population_by_city_annual の昼間人口に合わせます

夜間人口は current_population.population_by_small_area の人口です。

## 精度と限界

- 市区町村の合計の差は 5 年で 1.17% です（daytime.population_by_city_annual のガイドを参照）
- 2020 年の町丁・字等の昼間人口も推計です。政令指定都市の区で確かめた差は 4.7% です
- 町丁・字等ごとの差は、比べられる公表値が無いので確かめていません
- 再開発などで町丁・字等の中に大きな事業所や学校ができた場合の増加は反映しません。住宅が増えた分は、夜間人口の増減として入ります
- 買い物客・観光客は含みません（公表昼間人口も同じです）
