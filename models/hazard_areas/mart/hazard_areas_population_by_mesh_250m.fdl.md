---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: hazard_areas.population_by_mesh_250m
title:
  ja: 250m メッシュ別 災害の想定区域に住む人口（推計）
  en: Estimated population living in hazard areas by 250 m mesh
description:
  ja: '洪水・浸水継続時間・家屋倒壊等氾濫・津波・高潮・土砂災害の想定区域（国土数値情報）に住む人口・世帯数・年齢 3 区分の人口を、250m メッシュ（4
    分の 1 地域メッシュ）と市区町村の組ごとに推計したテーブルです。


    - 1 行が 1 つのメッシュと市区町村の組 × 区域の種類（hazard_type）× 区分（class）です。区分 all は、その種類のどれかの区分に入る人の合計です

    - 人口は 2020 年、区域は 2021〜2025 年度の版で、年がずれます

    - 区域は概略の位置で法定図書ではありません。重要事項説明などの根拠には使えません


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。


    出典: 国土交通省「国土数値情報（洪水浸水想定区域・津波浸水想定・高潮浸水想定区域・土砂災害警戒区域）」、総務省統計局「令和2年国勢調査」を Queria
    が加工して作成。'
  en: 'Estimated population, households and population in three age groups living
    in flood, flood duration, house collapse, tsunami, storm surge and landslide hazard
    areas (National Land Numerical Information), by pair of 250 m mesh (quarter regional
    mesh) and municipality.


    - Each row is one mesh and municipality × type of hazard area (hazard_type) ×
    class (class). Class all is the total of people in any class of that type

    - Population is from 2020 and hazard areas from the 2021 to 2025 editions

    - Areas are approximate and not legal documents. They cannot be used as grounds
    for explanations of important matters in real estate transactions


    The full method, accuracy and limits are in the guide for this table.


    Source: Processed by Queria from "National Land Numerical Information (flood inundation
    areas, tsunami inundation, storm surge inundation areas, sediment disaster warning
    zones)" (Ministry of Land, Infrastructure, Transport and Tourism) and "2020 Population
    Census" (Statistics Bureau).'
primary_key:
- city_code
- mesh_code
- hazard_type
- class
topics:
- 防災
- 災害
- 洪水
- 津波
- 土砂災害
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
- name: hazard_type
  title:
    ja: 区域の種類
    en: Zone type
  description:
    ja: flood（洪水浸水想定区域）、flood_duration（浸水継続時間）、flood_overflow（家屋倒壊等氾濫想定区域・氾濫流）、flood_bank_erosion（同・河岸侵食）、tsunami（津波浸水想定）、storm_surge（高潮浸水想定区域）、landslide（土砂災害警戒区域）
    en: 'flood (assumed flood inundation area), flood_duration (inundation duration),
      flood_overflow (assumed area of house collapse from flooding: overflow currents),
      flood_bank_erosion (same: riverbank erosion), tsunami (assumed tsunami inundation),
      storm_surge (assumed storm surge inundation area), landslide (sediment disaster
      warning area)'
  dimension: categorical
- name: class
  title:
    ja: 区分
    en: Category
  description:
    ja: 浸水深・浸水継続時間・警戒区域の別。all はその種類のすべての区分の合計（重なりは 1 回だけ数える）。区分の意味はテーブルの説明にある
    en: Distinction of inundation depth, inundation duration and warning area. all
      is the total of all categories of that type (overlaps counted only once). The
      meaning of the categories is in the table description
  dimension: categorical
- name: population
  title:
    ja: 区域内の人口（推計）
    en: Population within the area (estimate)
- name: households
  title:
    ja: 区域内の世帯数（推計）
    en: Number of households within the area (estimate)
  description:
    ja: 主世帯数（住宅に住む一般世帯）
    en: Number of principal households (private households living in dwellings)
- name: population_under_15
  title:
    ja: 区域内の 15 歳未満の人口（推計）
    en: Population under 15 within the area (estimate)
- name: population_65_over
  title:
    ja: 区域内の 65 歳以上の人口（推計）
    en: Population aged 65 and over within the area (estimate)
- name: population_75_over
  title:
    ja: 区域内の 75 歳以上の人口（推計）
    en: Population aged 75 and over within the area (estimate)
  description:
    ja: population_65_over の内数
    en: Included in population_65_over
- name: buildings
  title:
    ja: 区域内の建物数
    en: Number of buildings within the area
  description:
    ja: 人口が配られた建物のうち区域に入る棟数
    en: Number of buildings within the area among the buildings to which population
      was allocated
- name: population_share
  title:
    ja: 区域内の人口の割合
    en: Share of population within the area
  description:
    ja: population ÷ 同じ単位の建物ごとの推計の人口の合計
    en: population ÷ sum of the estimated per-building population in the same unit
metrics:
- name: population
  agg: sum
  expr: population
- name: households
  agg: sum
  expr: households
- name: population_65_over
  agg: sum
  expr: population_65_over
---
# 250m メッシュ別 災害の想定区域に住む人口（推計）

洪水・浸水継続時間・家屋倒壊等氾濫・津波・高潮・土砂災害の想定区域（国土数値情報）に住む人口・世帯数・年齢 3 区分の人口を、250m メッシュ（4 分の 1 地域メッシュ）と市区町村の組ごとに推計したテーブルです。1 行が 1 つのメッシュと市区町村の組 × 区域の種類（hazard_type）× 区分（class）です。区分 all は、その種類のどれかの区分に入る人の合計です。

数え方は、建物ごとの人口の推計（buildings.population_by_building）の建物の代表点が区域のポリゴンの中にあれば、その建物の人口・世帯数・年齢別人口を区域内に数えます。同じ建物が複数の河川の区域に入るときや、警戒区域と特別警戒区域が重なるときは、最も深い（長い、危ない）区分 1 つに数えます。

区域の種類と区分:
- flood（洪水浸水想定区域、想定最大規模）・tsunami（津波浸水想定）・storm_surge（高潮浸水想定区域）: depth_0m（浸水深 0.5m 未満）、depth_0_5m（0.5m 以上 3m 未満）、depth_3m（3m 以上 5m 未満）、depth_5m（5m 以上）。津波と高潮は都道府県ごとに区分の境が違うので、区分の下限の深さで振り分けます（「0.3m 以上 1m 未満」は depth_0m）
- flood_duration（浸水継続時間）: duration_0h（12 時間未満）、duration_12h（12 時間以上 24 時間未満）、duration_24h（24 時間以上 72 時間未満）、duration_72h（72 時間以上）
- flood_overflow・flood_bank_erosion（家屋倒壊等氾濫想定区域の氾濫流・河岸侵食）: inside
- landslide（土砂災害警戒区域、指定済みのもの）: warning（警戒区域で特別警戒区域でない所）、special_warning（特別警戒区域）

推計の限界:
- 人口は 2020 年、区域は 2021〜2025 年度の版で、年がずれます
- 建物が区域の境をまたぐときは、代表点のある側だけに数えます。建物ごとの推計の誤差を引き継ぎます。250m メッシュで比べた誤差（WAPE、人口で重み付け）は、PLATEAU のある市区町村で約 16%、地理院の建物だけで推計した市区町村で約 27% です
- 区域は国土数値情報に収録された分だけです。洪水は国と都道府県が指定した河川の区域で、市区町村が独自に作った区域や、内水氾濫は含みません。土砂災害は京都府、津波は香川県が未収録で、高潮は区域を設定していない都道府県があります。行が無い所には「区域が無い」場所と「収録していない」場所があります
- 区域は概略の位置で法定図書ではありません。重要事項説明などの根拠には使えません

精度: 市区町村が公表している区域内の人口と比べました。日野市の洪水（多摩川・浅川、想定最大規模）の公表値は 58,396 人（令和7年10月1日現在）で、同じ 2 河川の区域だけで数えると 61,937 人（+6%）でした。この表の日野市の flood は、ほかの河川（大栗川・三沢川）も含めて 65,330 人です。日立市（PLATEAU が無く、地理院の建物だけで推計した市）は、洪水の浸水深 3m 以上が公表値 3,545 人に対し 3,352 人、土砂災害警戒区域等が 3,743 人に対し 3,611 人、津波が 9,231 人に対し 7,964 人でした。日立市の洪水の浸水深 3m 未満（公表値 10,333 人、この表 5,059 人）と浸水継続時間 12 時間以上（6,857 人、2,720 人）は大きく下回りました。日立市の計画は、茨城県が令和7年3月28日に指定した二級河川 8 本（宮田川・鮎川・桜川など）の区域を含みますが、国土数値情報の 2025 年度版にはこれらの河川がありません。都道府県が新しく指定した区域は、国土数値情報に入るまでこの表に入りません。公表値も推計で、作り方と基準の年は市ごとに違います。

出典: 国土交通省「国土数値情報（洪水浸水想定区域・津波浸水想定・高潮浸水想定区域・土砂災害警戒区域）」、総務省統計局「令和2年国勢調査」を Queria が加工して作成。
