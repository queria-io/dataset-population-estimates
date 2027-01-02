---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: facility_distance.population_by_mesh_250m
title:
  ja: 250m メッシュ別 食料品店・医療機関まで一定の距離を超える人口（推計）
  en: Estimated population beyond a given distance from food stores and medical institutions
    by 250 m mesh
description:
  ja: '最寄りの食料品店と医療機関までの道路距離が 500m・1km を超える所に住む人口（総数・65 歳以上・75 歳以上）を、市区町村 × 250m メッシュごとに推計したテーブルです。


    - 1 行が 1 つの市区町村 × 250m メッシュ × 施設の種類（facility_type: food_store 食料品店、medical_institution
    医科の病院と診療所）です

    - 距離の遠さだけを数えた値です。自動車を使えるかどうかは見ていないので、買い物や通院に困っている人の数ではありません

    - 一覧に無い施設があると遠い人が実際より多く出ます。医療機関の約 18% は位置が町・大字・丁目までしか決まっておらず、population_approximate_location
    が population に近い地域は距離がずれている可能性が高いです


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。


    出典: 総務省統計局「令和2年国勢調査」、国土地理院「国土地理院最適化ベクトルタイル」、地方厚生局「保険医療機関・保険薬局の指定一覧」、Queria の店舗・施設データセット（poi）を
    Queria が加工して作成。'
  en: 'Estimated population (total, aged 65 and over, aged 75 and over) living more
    than 500 m and more than 1 km by road from the nearest food store and the nearest
    medical institution, by municipality × 250 m mesh.


    - Each row is one municipality × 250 m mesh × type of facility (facility_type:
    food_store, or medical_institution for hospitals and medical clinics)

    - The values count distance only. Access to a car is not considered, so they are
    not the number of people who have difficulty shopping or visiting a doctor

    - A facility missing from the lists makes more people look far away. About 18%
    of medical institutions are located only to the town or block level; where population_approximate_location
    is close to population, distances are likely to be off


    The full method, accuracy and limits are in the guide for this table.


    Source: Processed by Queria from "2020 Population Census" (Statistics Bureau),
    "GSI Optimized Vector Tiles" (Geospatial Information Authority of Japan), "Lists
    of designated insurance medical institutions and pharmacies" (Regional Bureaus
    of Health and Welfare), and the Queria places dataset (poi).'
primary_key:
- city_code
- mesh_code
- facility_type
topics:
- 買い物
- 医療
- 高齢者
- 人口
- 推計
columns:
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
  description:
    ja: 建物が入る町丁・字等の市区町村
    en: Municipality of the town and block area containing the building
  entity: jp.city
- name: mesh_code
  title:
    ja: 250m メッシュコード
    en: 250m mesh code
  description:
    ja: 建物の代表点が入る 4 分の 1 地域メッシュ（10 桁）。市区町村の境をまたぐメッシュは市区町村ごとに行が分かれる
    en: Quarter regional mesh (10 digits) containing the representative point of the
      building. Meshes straddling municipal boundaries have separate rows per municipality
  entity: jp.mesh
- name: facility_type
  title:
    ja: 施設の種類
    en: Type of facility
  description: food_store（食料品店）、medical_institution（医療機関。医科の病院と診療所）
  dimension: categorical
- name: population
  title:
    ja: 人口（推計）
    en: Population (estimate)
  description: 建物ごとの推計の人口の合計
- name: population_65_over
  title: 65 歳以上の人口（推計）
- name: population_75_over
  title: 75 歳以上の人口（推計）
  description:
    ja: population_65_over の内数
    en: Included in population_65_over
- name: population_beyond_500m
  title: 最寄りの施設まで 500m を超える人口（推計）
  description: 道路距離。1km を超える人口を含む
- name: population_65_over_beyond_500m
  title: 最寄りの施設まで 500m を超える 65 歳以上の人口（推計）
- name: population_75_over_beyond_500m
  title: 最寄りの施設まで 500m を超える 75 歳以上の人口（推計）
- name: population_beyond_1000m
  title: 最寄りの施設まで 1km を超える人口（推計）
  description: 道路距離
- name: population_65_over_beyond_1000m
  title: 最寄りの施設まで 1km を超える 65 歳以上の人口（推計）
- name: population_75_over_beyond_1000m
  title: 最寄りの施設まで 1km を超える 75 歳以上の人口（推計）
- name: mean_distance_m
  title: 最寄りの施設までの道路距離の平均（m）
  description: 人口で重みを付けた平均。道路で施設につながらない建物を除く
- name: population_approximate_location
  title: 最寄りの施設の位置が粗い人口（推計）
  description: 最寄りの施設の位置が町・大字・丁目までしか決まっていない建物の人口。population に対する割合が高い地域は、距離の値が実際とずれている可能性が高い。食料品店は
    0
metrics:
- name: population_beyond_500m
  agg: sum
  expr: population_beyond_500m
- name: population_65_over_beyond_500m
  agg: sum
  expr: population_65_over_beyond_500m
- name: population_65_over_beyond_1000m
  agg: sum
  expr: population_65_over_beyond_1000m
---
# 250m メッシュ別 食料品店・医療機関まで一定の距離を超える人口（推計）

最寄りの食料品店と医療機関までの道路距離が 500m・1km を超える所に住む人口を、市区町村 × 250m メッシュごとに推計したテーブルです。総数・65 歳以上・75 歳以上の人口があります。1 行が 1 つの市区町村 × 250m メッシュ × 施設の種類（facility_type）です。

数え方は、建物ごとの人口の推計（buildings.population_by_building）の建物の代表点から最寄りの施設までの道路距離を測り、距離が 500m・1km を超える建物の人口を合計します。自動車を使えるかどうかは見ていません。距離の遠さだけを数えた値で、買い物や通院に困っている人の数ではありません。

施設:
- food_store（食料品店）: Queria の店舗・施設の一覧（poi）のうち、日本標準産業分類の細分類が各種食料品小売業・野菜小売業・果実小売業・食肉小売業・鮮魚小売業・コンビニエンスストア・ドラッグストア・百貨店と総合スーパーの店。閉店と分かった店は除きます
- medical_institution（医療機関）: 地方厚生局の保険医療機関の一覧（毎月更新）にある医科の病院と診療所で、現存のもの。歯科と薬局は含みません。所在地から求めた座標を使い、市区町村までしか位置が決まらなかった施設（約 0.5%）は使いません

道路距離: 国土地理院最適化ベクトルタイルの道路中心線（高速道路を除く。徒歩道・石段を含む）を 20m 以下に区切ってつなぎ、建物の代表点と施設をそれぞれ最寄りの道路上の点に結びます。距離は、建物から道路までの直線距離、道路に沿った最短の距離、道路から施設までの直線距離の合計です。坂・信号・歩道の有無・一方通行は見ていません。道路で施設につながらない建物（道路の無い離島など、65 歳以上の人口の約 0.1%）は、500m・1km のどちらも超えるものとして数えます。

推計の限界:
- 人口は 2020 年（令和2年国勢調査）、施設はビルドした時点の一覧で、年がずれます
- 建物ごとの推計の誤差を引き継ぎます。250m メッシュで比べた誤差（WAPE、人口で重み付け）は、PLATEAU のある市区町村で約 16%、地理院の建物だけで推計した市区町村で約 27% です
- 一覧に無い施設があると、遠い人が実際より多く出ます。食料品店の一覧にある飲食料品小売業の店の数は、経済センサス‐活動調査の事業所数に対して茨城県で 85%、長崎県で 76% でした。施設を無作為に 10% 抜くと、500m を超える 65 歳以上の人口の割合は県全体で約 2 ポイント、20% 抜くと約 4 ポイント増えました。小さい市町村では 10 ポイント以上動くことがあります
- 医療機関の約 18% は、所在地から求めた位置が町・大字・丁目までしか決まっていません。最寄りの医療機関がそのような施設になる人は全国の人口の約 18% で、その割合が 50% 以上の市区町村が 316 あります（福井県・愛知県・岐阜県・富山県などに多い）。population_approximate_location がその人口です。この値が population に近い地域では、距離を実際とずれて数えている可能性が高いので、値を比べるときに確かめてください
- 移動販売・宅配・通院の送迎などは見ていません

精度: 医療機関は、住宅・土地統計調査（平成30年）の「最寄りの医療機関までの距離」（調査区の中心から道路に沿った最短距離）と比べました。高齢者のいる世帯のうち 500m 未満の割合（国土交通省 都市モニタリングシートに収録の 1,236 市区町村）に対し、この表と同じ方法で求めた 65 歳以上の人口の割合は、平均で 3.2 ポイント低く、差の絶対値の平均は 9.0 ポイント（中央値 6.8 ポイント）、相関係数は 0.87 でした。24 都道府県で、都道府県ごとの差の平均が 5 ポイント以内でした。最寄りの医療機関の位置が粗い人口の割合が 10% 未満の 347 市区町村では平均の差は 1.0 ポイント、10% 以上の市区町村では約 5 ポイントでした。差の理由は 2 つあります。保険医療機関でない診療所（事業所や施設の中の診療所など）がこの表の一覧に無いことと、所在地から求めた座標が町・大字までしか決まらない施設が約 18% あることです。2020 年の医療機関の一覧（国土数値情報、約 11 万施設。この表の一覧は約 9.6 万施設）で同じ計算をすると、平均の差は +1.2 ポイント、差の絶対値の平均は 8.2 ポイントで、直線距離で数えると約 23 ポイント高くなりました。住宅・土地統計調査は標本調査で、市区町村の値には標本の誤差があります。令和5年の同じ調査（都道府県と 21 大都市の値だけが公表されています）とも比べました。65 歳以上の単身と高齢夫婦の主世帯のうち 500m 以上の割合に対し、この表の 65 歳以上の人口の割合は、47 都道府県で平均 1.6 ポイント高く、差の絶対値の平均は 3.2 ポイント、相関係数は 0.95 でした（1km 以上は +0.4・2.0・0.97）。差が大きいのは奈良県（+11.9）・栃木県（+10.2）・岐阜県（+8.9）です。21 大都市では平均 3.0 ポイント低く、差の絶対値の平均は 5.5 ポイント、相関係数は 0.75 で、千葉市（+18.7）・相模原市（−17.2）・北九州市（−17.0）の差が大きくなりました。食料品店は、同じ定義の公表値が無く、答え合わせをしていません。

出典: 総務省統計局「令和2年国勢調査」、国土地理院「国土地理院最適化ベクトルタイル」、地方厚生局「保険医療機関・保険薬局の指定一覧」、Queria の店舗・施設データセット（poi）を Queria が加工して作成。

## English

Estimated population living more than 500 m and more than 1 km by road from the nearest food store and the nearest medical institution, by municipality × 250 m mesh, for the total population, people aged 65 and over, and people aged 75 and over. Each row is one municipality × 250 m mesh × type of facility (facility_type).

The road distance from the representative point of each building of the building estimates (buildings.population_by_building) to the nearest facility is measured, and the population of buildings beyond 500 m and beyond 1 km is summed. Access to a car is not considered. The values count distance only, not the number of people who have difficulty shopping or visiting a doctor.

Facilities:
- food_store: places in the Queria places dataset (poi) whose detailed class in the Japan Standard Industrial Classification is grocery stores, vegetable stores, fruit stores, meat stores, fish stores, convenience stores, drugstores, or department stores and general merchandise supermarkets. Places known to be closed are excluded
- medical_institution: hospitals and clinics (medical, not dental) currently in the lists of insurance medical institutions of the Regional Bureaus of Health and Welfare (updated monthly). Pharmacies are not included. Coordinates come from the address; institutions located only to the municipality are not used

Road distance: road centerlines of the GSI Optimized Vector Tiles (excluding motorways, including footpaths and stairs) are cut into pieces of 20 m or less and connected. Buildings and facilities are each attached to the nearest point on a road. The distance is the straight distance from the building to the road, the shortest distance along roads, and the straight distance from the road to the facility. Slopes, signals, sidewalks and one-way streets are not considered. Buildings not connected to a facility by road (such as on islands without roads, about 0.1% of the population aged 65 and over) are counted as beyond both 500 m and 1 km.

Limits of the estimate:
- Population is from 2020 (2020 Population Census) and facilities are from the lists at build time
- The errors of the building estimates carry over: the population-weighted WAPE at 250 m meshes is about 16% in municipalities with PLATEAU and about 27% in municipalities estimated from GSI buildings only
- A facility missing from the lists makes more people look far away. The number of food and beverage retail places in the food store list was 85% of the establishments in the Economic Census for Business Activity in Ibaraki and 76% in Nagasaki. Removing 10% of facilities at random raised the share of people aged 65 and over beyond 500 m by about 2 points for a whole prefecture, and removing 20% by about 4 points. In small municipalities it can move by more than 10 points
- About 18% of medical institutions are located only to the town or block level from their address. For about 18% of the national population the nearest medical institution is such an institution, and in 316 municipalities the share is 50% or more (many in Fukui, Aichi, Gifu and Toyama). population_approximate_location is that population. Where it is close to population, distances are likely to be off, so check it before comparing values
- Mobile shops, delivery and transport services to clinics are not considered

Accuracy: for medical institutions, compared with "distance to the nearest medical institution" (the shortest distance along roads from the center of the enumeration district) of the 2018 Housing and Land Survey. Against the share of households with elderly members within 500 m (1,236 municipalities in the Urban Monitoring Sheet of the Ministry of Land, Infrastructure, Transport and Tourism), the share of the population aged 65 and over computed with the method of this table was 3.2 points lower on average, with a mean absolute difference of 9.0 points (median 6.8) and a correlation of 0.87. In 24 prefectures the mean difference was within 5 points. In the 347 municipalities where less than 10% of the population has an approximately located nearest institution the mean difference was 1.0 point, and about 5 points in the others. There are two reasons for the difference: clinics that are not insurance medical institutions (such as clinics inside workplaces and facilities) are not in the list of this table, and about 18% of institutions are located only to the town level from their address. The same computation with the 2020 list of medical institutions (National Land Numerical Information, about 110,000 institutions; the list of this table has about 96,000) gave a mean difference of +1.2 points and a mean absolute difference of 8.2 points; counting by straight distance gave a share about 23 points higher. The Housing and Land Survey is a sample survey, and municipal values have sampling errors. It was also compared with the 2023 survey, which publishes values for prefectures and 21 major cities only. Against the share of principal households of single people aged 65 and over and of elderly couples at 500 m or more, the share of the population aged 65 and over in this table was 1.6 points higher on average in the 47 prefectures, with a mean absolute difference of 3.2 points and a correlation of 0.95 (+0.4, 2.0 and 0.97 for 1 km or more). The largest differences were in Nara (+11.9), Tochigi (+10.2) and Gifu (+8.9). In the 21 major cities it was 3.0 points lower on average, with a mean absolute difference of 5.5 points and a correlation of 0.75; Chiba (+18.7), Sagamihara (−17.2) and Kitakyushu (−17.0) differed most. For food stores there is no published value with the same definition, so they were not checked.

Source: Processed by Queria from "2020 Population Census" (Statistics Bureau), "GSI Optimized Vector Tiles" (Geospatial Information Authority of Japan), "Lists of designated insurance medical institutions and pharmacies" (Regional Bureaus of Health and Welfare), and the Queria places dataset (poi).
