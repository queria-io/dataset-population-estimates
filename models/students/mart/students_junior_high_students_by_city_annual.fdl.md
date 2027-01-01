---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: students.junior_high_students_by_city_annual
title:
  ja: 市区町村別 中学校の生徒数（3 年先までの推計）
  en: Junior high school students by municipality (estimates up to 3 years ahead)
description:
  ja: '中学校の生徒数を、市区町村（政令指定都市は区）ごとに、最新の調査年と 3 年先まで持つテーブルです。将来の値は、いまいる児童生徒を 1 年に 1 学年ずつ進めた推計です。


    - 1 行が 1 つの市区町村（政令指定都市は区） × 年です。is_forecast が false の年は調査の値、true の年は推計です

    - 住んでいる子どもの数ではなく、その市区町村にある中学校（国立・公立・私立）に通う生徒の数です。義務教育学校と中等教育学校は含みません

    - 過去の年から推計した 3 年先の値と調査の値の差（WAPE）は 1.7% でした


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。


    出典: 文部科学省「学校基本調査」を Queria が加工して作成。'
  en: 'Number of junior high school students by municipality (wards for designated
    cities) for the latest survey year and up to 3 years ahead. Future values are
    estimates that move current pupils up one grade each year.


    - Each row is one municipality (ward for designated cities) × year. Years with
    is_forecast = false are survey values, and years with true are estimates

    - It counts students attending junior high schools (national, public and private)
    located in the municipality, not children living there. Compulsory education schools
    and secondary education schools are not included

    - The difference (WAPE) between estimates 3 years ahead made from a past year
    and the survey values was 1.7%


    The full method, accuracy and limits are in the guide for this table.


    Source: Processed by Queria from "School Basic Survey" (Ministry of Education,
    Culture, Sports, Science and Technology).'
primary_key:
- city_code
- year
topics:
- 学校基本調査
- 中学校
- 生徒数
- 少子化
- 将来推計
- 推計
columns:
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
  description:
    ja: 中学校がある市区町村。政令指定都市は区
    en: Municipality where the schools are located. Wards for designated cities
  entity: jp.city
- name: prefecture
  title: 都道府県名
- name: city_and_county
  title: 市区町村名
  description: 政令指定都市は市と区、町村は郡を含む
- name: year
  title: 年
  description: 毎年 5 月 1 日現在
- name: is_forecast
  title:
    ja: 推計の年か
    en: Whether the year is an estimate
  description: false は学校基本調査の値、true は推計
- name: students
  title:
    ja: 生徒数
    en: Students
  description: 中学校の 1〜3 年生の計（国立・公立・私立、男女の計）
metrics:
- name: students
  agg: sum
  expr: students
---
# 市区町村別 中学校の生徒数（3 年先までの推計）

中学校の生徒数を、市区町村（政令指定都市は区）ごとに、最新の調査年と 3 年先まで持つテーブルです。1 行が 1 つの市区町村（政令指定都市は区） × 年です。

作り方: いまいる児童生徒を 1 年に 1 学年ずつ進めます。中学 1 年生になるときだけ、市区町村ごとの「最新の年の中学 1 年生 ÷ 前の年の小学 6 年生」を掛けます。この比で、ほかの市区町村や私立の中学校への進学、進学のときの転居を反映します。2 年生と 3 年生に上がるときの増減は見ていません。前の年に小学 6 年生がいない市区町村では比を 1 とします。

3 年先までにしているのは、3 年先の中学 1 年生が、いまの小学 4 年生で、すべての学年がすでに小学校か中学校にいるためです。

使い方と限界:
- その市区町村にある中学校に通う生徒の数です。住んでいる子どもの数ではありません
- 学校基本調査の中学校の値で、義務教育学校と中等教育学校の前期課程は含みません。義務教育学校に変わる学校がある市区町村では、値が大きく外れることがあります
- 学校の新設・閉校と、大きな住宅開発による転入は見ていません
- 学校ごとの値はありません

精度: 2022・2023・2024 年を起点に同じ方法で推計し、その後の学校基本調査の値と比べた差（WAPE）です。右端は、起点の年の人数がそのまま続くとした場合です。

| 何年先か | 市区町村（1,721） | 政令指定都市の区 | 起点の年のまま（市区町村） |
| --- | --- | --- | --- |
| 1 年（2024→2025） | 0.66% | 0.75% | 1.99% |
| 2 年（2023→2025） | 1.18% | 1.25% | 3.58% |
| 3 年（2022→2025） | 1.73% | 1.72% | 5.12% |

区の境界が変わった浜松市は、2 年先と 3 年先の比較に入っていません。

出典: 文部科学省「学校基本調査」を Queria が加工して作成。

## English

Number of junior high school students by municipality (wards for designated cities) for the latest survey year and up to 3 years ahead. Each row is one municipality (ward for designated cities) × year.

Method: current pupils move up one grade each year. Only on entry to grade 1 of junior high school, the number is multiplied by "junior high school grade 1 in the latest year ÷ elementary school grade 6 in the previous year" of the municipality. This ratio reflects entry to schools in other municipalities, entry to private schools, and moves at entry. Changes between grades 1, 2 and 3 are not considered. Municipalities with no grade 6 pupils in the previous year use a ratio of 1.

The table stops at 3 years ahead because students in grade 1 three years ahead are in grade 4 of elementary school now, so every grade is already in school.

Use and limits:
- It counts students attending junior high schools located in the municipality, not children living there
- Values are for junior high schools in the School Basic Survey. Compulsory education schools and the lower division of secondary education schools are not included. Where a school becomes a compulsory education school, the estimate can be far off
- New schools, closures, and moves into large housing developments are not considered
- There are no values by school

Accuracy: the difference (WAPE) from later School Basic Survey values when the same method starts from 2022, 2023 and 2024. The last column keeps the number of the starting year.

| Years ahead | Municipalities (1,721) | Wards of designated cities | No change (municipalities) |
| --- | --- | --- | --- |
| 1 (2024→2025) | 0.66% | 0.75% | 1.99% |
| 2 (2023→2025) | 1.18% | 1.25% | 3.58% |
| 3 (2022→2025) | 1.73% | 1.72% | 5.12% |

Hamamatsu City, whose ward boundaries changed, is not in the comparison for 2 and 3 years ahead.

Source: Processed by Queria from "School Basic Survey" (Ministry of Education, Culture, Sports, Science and Technology).
