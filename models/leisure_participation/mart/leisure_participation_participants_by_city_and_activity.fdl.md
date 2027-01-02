---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: leisure_participation.participants_by_city_and_activity
title:
  ja: 市区町村別 趣味・スポーツなどをする人の数（推計）
  en: Estimated participants in hobbies, sports, and other activities by municipality
description:
  ja: '学習・スポーツ・趣味・ボランティア活動・旅行の 91 種類について、1 年間にその行動をした 10 歳以上の人の数と割合を、市区町村と男女ごとに持つテーブルです。値は
    2021 年の推計です。


    - 同じ都道府県の市区町村の差は、年齢・仕事の有無・職業の違いだけで付けています。近くの施設などの違いは入りません

    - 1 人が複数の行動をするので、行動の種類を足さず、分野の合計は「総数」の行を使います

    - 都市の規模別の公表値と比べた差は平均 0.49 ポイントです（都道府県の値のままは 0.79）。市区町村ごとの差は確かめていません


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。


    出典: 総務省統計局「令和3年社会生活基本調査」「令和2年国勢調査」を Queria が加工して作成。'
  en: 'Number and percentage of people aged 10 and over who did each of 91 activities
    in learning, sports, hobbies, volunteering, and travel during one year, by municipality
    and sex. Values are estimates for 2021.


    - Differences between municipalities in the same prefecture come only from age,
    employment, and occupation. Nearby facilities and other local features are not
    reflected

    - One person can do several activities, so do not add them up. Use the 総数 (total)
    rows for the total of a group

    - The average difference from published values by city size is 0.49 points (0.79
    with the prefecture rates as they are). The difference for each municipality has
    not been checked


    The full method, accuracy and limits are in the guide for this table.


    Source: Processed by Queria from the "2021 Survey on Time Use and Leisure Activities"
    and the "2020 Population Census" (Statistics Bureau).'
primary_key:
- city_code
- sex_code
- activity_group
- activity_code
topics:
- 行動者率
- 趣味
- スポーツ
- 学習
- ボランティア
- 旅行
- 社会生活基本調査
- 推計
temporal_coverage:
  start: '2021'
  end: '2021'
columns:
- name: city_code
  title:
    ja: 市区町村コード
    en: Municipality code
  description:
    ja: 標準地域コード5桁。政令指定都市と東京都は区
    en: Five-digit standard area code. Wards for designated cities and Tokyo
  entity: jp.city
- name: prefecture
  title:
    ja: 都道府県名
    en: Prefecture
- name: city_and_county
  title:
    ja: 市区町村名
    en: Municipality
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
- name: activity_group
  title:
    ja: 生活行動の分野
    en: Activity group
  description:
    ja: 学習・自己啓発・訓練、スポーツ、趣味・娯楽、ボランティア活動、旅行・行楽
    en: One of five groups in Japanese (learning, sports, hobbies, volunteering, and
      travel)
- name: activity_code
  title:
    ja: 行動の種類コード
    en: Activity code
  description:
    ja: 分野の中での符号。activity_group と一緒に使う。0 と 00 は総数
    en: Code within the group. Use it with activity_group. 0 and 00 are totals
- name: activity
  title:
    ja: 行動の種類
    en: Activity
- name: participants
  title:
    ja: 推計の行動者数
    en: Estimated participants
  description:
    ja: 1 年間にその行動をした人の数
    en: Number of people who did the activity during the year
- name: participation_rate
  title:
    ja: 推計の行動者率
    en: Estimated participation rate
  description:
    ja: 10歳以上の人口に対する割合（％）
    en: Percentage of the population aged 10 and over
- name: population
  title:
    ja: 10歳以上の人口
    en: Population aged 10 and over
  description:
    ja: 令和2年国勢調査。どの行動の行にも同じ値が入る
    en: 2020 Population Census. The same value is in every activity row
---
# 市区町村別 趣味・スポーツなどをする人の数（推計）

学習・スポーツ・趣味・ボランティア活動・旅行の 91 種類について、1 年間にその行動をした人の数と割合（行動者率）を、市区町村と男女ごとに持つテーブルです。対象は 10 歳以上の人です。1 行が 1 つの市区町村 × 男女 × 行動の種類です。値はすべて推計値です。

作り方:
1. 仕事をしている人は、全国の男女・年齢階級別の行動者率に、職業ごとの行動者率の比を掛けて、市区町村の男女・年齢・職業別の就業者数に掛けます
2. 仕事をしていない人と 10〜14歳は、全国の男女・年齢階級別の行動者率を人口に掛けます
3. 都道府県 × 男女の公表の行動者率に合計が一致するように、行動の種類ごとに同じ比を掛けます

使い方と限界:
- 同じ都道府県の市区町村の差は、年齢・仕事の有無・職業の違いだけで付けています。スキー場や海が近い、映画館があるといった地域の違いは入りません
- 行動者率は 2020年10月20日から2021年10月19日までの 1 年間の値で、感染症の流行で旅行や観覧が少なかった時期です。人口は 2020年10月1日現在です
- 1 人が複数の行動をするので、行動の種類を足すと人数が重なります。分野ごとの合計は、行動の種類が「総数」の行を使います
- 人口は年齢の分からない人を含みません
- 政令指定都市と東京都は区ごとの行です。浜松市は 2024 年の再編の前の 7 つの区です。国勢調査で人口が 0 の福島県双葉町は行がありません

精度: 社会生活基本調査が公表している都市の規模別（大都市・中都市・小都市Ａ・小都市Ｂ・町村）の行動者率と比べた差の平均です。市区町村の推計を規模ごとに足して、総数を除く 86 種類で比べました。都市の規模別の値は推計に使っていません。

| | 都道府県の行動者率のまま | この表 |
| --- | --- | --- |
| 86 種類の平均 | 0.79 ポイント | 0.49 ポイント |
| 大都市 | 0.67 | 0.44 |
| 中都市 | 0.35 | 0.24 |
| 小都市Ａ | 0.43 | 0.32 |
| 小都市Ｂ | 1.35 | 0.83 |
| 町村 | 1.12 | 0.63 |

86 種類のうち 73 種類で、都道府県の行動者率のままより差が小さくなりました。旅行・行楽は差が大きく、平均 1.39 ポイントです。市区町村 1 つずつの差は、公表値が無いため確かめていません。

出典: 総務省統計局「令和3年社会生活基本調査」「令和2年国勢調査」を Queria が加工して作成。

## English

Number and percentage of people who did each of 91 activities in learning, sports, hobbies, volunteering, and travel during one year, by municipality and sex. It covers people aged 10 and over. Each row is one municipality × sex × activity. All values are estimates.

Method:
1. For employed persons, the national participation rate by sex and age group is multiplied by the ratio of the rate of each occupation, and then by the number of employed persons by sex, age, and occupation of the municipality
2. For persons who are not employed and for ages 10 to 14, the national participation rate by sex and age group is multiplied by the population
3. The same ratio is applied to each activity so that the sums match the published participation rates by prefecture and sex

Use and limits:
- Differences between municipalities in the same prefecture come only from age, employment, and occupation. Local features such as nearby ski slopes, beaches, or cinemas are not reflected
- Participation rates are for the year from October 20, 2020 to October 19, 2021, when travel and attendance were low because of the pandemic. The population is as of October 1, 2020
- One person can do several activities, so do not add up activities. For the total of a group, use the rows whose activity is 総数 (total)
- The population does not include persons of unknown age
- Designated cities and Tokyo have rows for each ward. Hamamatsu City has the seven wards before the 2024 reorganization. Futaba Town in Fukushima, whose census population was 0, has no rows

Accuracy: the average difference from the participation rates by city size published by the same survey (large cities, medium cities, small cities A and B, and towns and villages). The estimates were summed by city size and compared for 86 activities, excluding totals. The values by city size are not used in the estimates.

| | Prefecture rates as they are | This table |
| --- | --- | --- |
| Average of 86 activities | 0.79 points | 0.49 points |
| Large cities | 0.67 | 0.44 |
| Medium cities | 0.35 | 0.24 |
| Small cities A | 0.43 | 0.32 |
| Small cities B | 1.35 | 0.83 |
| Towns and villages | 1.12 | 0.63 |

The difference was smaller than with the prefecture rates for 73 of the 86 activities. It is large for travel, 1.39 points on average. The difference for each municipality could not be checked because there are no published values.

Source: Processed by Queria from the "2021 Survey on Time Use and Leisure Activities" and the "2020 Population Census" (Statistics Bureau).
