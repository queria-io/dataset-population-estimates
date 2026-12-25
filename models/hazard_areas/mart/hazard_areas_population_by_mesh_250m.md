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

## English

Estimated population, households and population in three age groups living in flood, flood duration, house collapse, tsunami, storm surge and landslide hazard areas (National Land Numerical Information), by pair of 250 m mesh (quarter regional mesh) and municipality. Each row is one mesh and municipality × type of hazard area (hazard_type) × class (class). Class all is the total of people in any class of that type.

A building of the building estimates (buildings.population_by_building) is counted in a hazard area when its representative point is inside the area polygon, with its population, households and population by age When a building is in the areas of several rivers, or in both a warning and a special warning zone, it is counted once in the deepest (longest, most dangerous) class.

Types and classes:
- flood (flood inundation areas, maximum assumed rainfall), tsunami and storm_surge: depth_0m (under 0.5 m), depth_0_5m (0.5 to 3 m), depth_3m (3 to 5 m), depth_5m (5 m or more). Tsunami and storm surge classes differ by prefecture, so they are assigned by the lower bound of the class ("0.3 to 1 m" is depth_0m)
- flood_duration: duration_0h (under 12 hours), duration_12h (12 to 24 hours), duration_24h (24 to 72 hours), duration_72h (72 hours or more)
- flood_overflow and flood_bank_erosion (house collapse areas by overflow and by bank erosion): inside
- landslide (designated sediment disaster warning zones): warning (warning zone outside special warning zones), special_warning

Limits of the estimate:
- Population is from 2020 and hazard areas from the 2021 to 2025 editions
- A building that crosses the edge of an area is counted only on the side of its representative point. The errors of the building estimates carry over: the population-weighted WAPE at 250 m meshes is about 16% in municipalities with PLATEAU and about 27% in municipalities estimated from GSI buildings only
- Only the hazard areas in National Land Numerical Information are included. Flood areas are those of rivers designated by the national and prefectural governments; areas made by municipalities and pluvial flooding are not included. Landslide zones of Kyoto and tsunami areas of Kagawa are not included, and some prefectures have not set storm surge areas. A missing row can mean no hazard area or an area that is not included
- Areas are approximate and not legal documents. They cannot be used as grounds for explanations of important matters in real estate transactions

Accuracy: compared with the population in hazard areas published by municipalities. For flooding of the Tama and Asa rivers (maximum assumed rainfall) in Hino City, the published value is 58,396 (as of October 1, 2025); counting only the areas of these two rivers gives 61,937 (+6%). The flood rows of Hino in this table also include other rivers (Oguri and Misawa) and total 65,330. In Hitachi City (no PLATEAU, estimated from GSI buildings only), flood depth of 3 m or more was 3,352 against a published 3,545, landslide warning zones 3,611 against 3,743, and tsunami 7,964 against 9,231. Flood depth under 3 m (published 10,333, this table 5,059) and flood duration of 12 hours or more (6,857 and 2,720) in Hitachi are much lower. The city's plan includes the areas of eight second-class rivers (such as the Miyata, Ayu and Sakura) designated by Ibaraki Prefecture on March 28, 2025, which are not in the 2025 edition of National Land Numerical Information. Areas newly designated by prefectures are not in this table until they are added to National Land Numerical Information. Published values are also estimates, and their methods and base years differ by municipality.

Source: Processed by Queria from "National Land Numerical Information (flood inundation areas, tsunami inundation, storm surge inundation areas, sediment disaster warning zones)" (Ministry of Land, Infrastructure, Transport and Tourism) and "2020 Population Census" (Statistics Bureau).
