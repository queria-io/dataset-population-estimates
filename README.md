# dataset-population-estimates

公的統計の公表値から Queria が推計した人口のデータセットです。公表されていない細かい単位
（1km メッシュ・町丁目）の昼間人口や年収階級別の世帯数・消費支出などを、市区町村の公表値を按分して作ります。

推計値であり、統計を作った国の機関が公表した数字ではありません。人口と世帯数の表は、市区町村ごとに合計すると
公表値に一致するように作り、dbt のテストで確かめています。各年1月1日の人口は、2020 年と 2025 年の国勢調査の人口に合わせ、ほかの年を住民基本台帳の増減で決めます。

## 表

- `daytime.population_by_mesh_1km`: 1km メッシュ別の昼間人口
- `daytime.population_by_small_area`: 町丁・字等別の昼間人口と従業者数
- `daytime.population_by_age_and_small_area`: 町丁・字等 × 男女 × 年齢 5 区分の昼間人口と夜間人口
- `daytime.population_by_city_annual`・`population_by_small_area_annual`: 市区町村別・町丁・字等別の各年1月1日の昼間人口（2021 年から）。2020 年の国勢調査の昼間人口を、夜間人口の増減で進める
- `daytime.population_by_mesh_250m_annual`: 250m メッシュ別の各年1月1日の昼間人口と夜間人口（2021 年から）。町丁・字等の値を、建物ごとの推計人口と住宅以外の建物の床面積の割合で分ける
- `household_income.households_by_small_area`: 町丁・字等別・世帯の年間収入階級別の世帯数
- `household_income.households_by_mesh_250m`: 250m メッシュ別・世帯の年間収入階級別の世帯数
- `household_savings.households_by_city`: 市区町村別・世帯の貯蓄現在高の階級別の世帯数
- `household_savings.households_by_small_area`: 町丁・字等別・世帯の貯蓄現在高の階級別の世帯数。市区町村の中の差は、住宅の所有の関係の違いだけから計算した目安
- `household_spending.expenditure_by_small_area`: 町丁・字等別の1か月間の消費支出（合計と10大費目）
- `household_spending.expenditure_by_mesh_250m`: 250m メッシュ別の1か月間の消費支出（合計と10大費目）
- `household_spending.expenditure_by_city_and_item`: 市区町村 × 家計調査の 677 項目別の、二人以上の世帯の 1 世帯当たりの年間の支出（2021〜2025 年の平均）。家計調査の 52 都市の値を、距離・所得・65 歳以上の割合の近さで重み付けして推計する
- `future_population.population_by_small_area`: 町丁・字等別の男女・年齢別の将来推計人口（2025〜2050年）
- `buildings.population_by_building`: 全国の建物 1 棟ごとの世帯数と人口（PLATEAU の建物と、PLATEAU に無い所は地理院の建物）。年齢 4 区分の人口、1 人世帯と 65 歳以上のいる世帯の数つき
- `buildings.population_share_by_age`: 町丁・字等 × 建物の区分ごとの男女・年齢 5 歳階級の人口の割合
- `buildings.household_share_by_type`: 町丁・字等 × 建物の区分ごとの世帯の型（世帯人員・家族類型・高齢者や子どものいる世帯）の割合
- `hazard_areas.population_by_small_area`・`population_by_mesh_250m`・`population_by_city`: 洪水・津波・高潮・土砂災害などの想定区域（国土数値情報）に住む人口・世帯数・年齢 3 区分の人口。建物ごとの推計の建物の代表点が区域の中にあるかで数える
- `facility_distance.population_by_mesh_250m`・`population_by_city`: 最寄りの食料品店（poi）と医療機関（mhlw の保険医療機関の病院と診療所）までの道路距離が 500m・1km を超える所に住む人口（総数・65 歳以上・75 歳以上）。建物ごとの推計の建物の代表点から、地理院の道路中心線に沿った距離を測る（`road_distance.py`）
- `care_certification.certified_persons_by_small_area`: 町丁・字等別の要介護・要支援の認定者数（65 歳以上、2024 年度末）。介護保険施設に住む人を人口から分け、保険者の年齢階級別の率で配る
- `students.junior_high_students_by_city_annual`: 市区町村別の中学校の生徒数。最新の調査年と 3 年先までの推計
- `employment.employees_by_city_and_industry_annual`: 市区町村 × 産業大分類別の民営の従業者数（2012〜2024 年の毎年）。経済センサスの間の年は、前後の調査を直線でつなぐ
- `employment.employed_persons_by_income_and_city`: 市区町村 × 男女別の、主な仕事の年間所得 5 区分の有業者数（2022 年 10 月 1 日）。職業の構成と 1 人あたりの課税対象所得で、都道府県の公表値を分ける
- `leisure_participation.participants_by_city_and_activity`: 市区町村 × 男女別の、学習・スポーツ・趣味・ボランティア活動・旅行の 91 種類をした人の数と割合（2021 年）。年齢・仕事の有無・職業の構成で、都道府県の公表値を分ける
- `current_population.population_by_small_area`: 町丁・字等別の各年1月1日の人口（2021年から住民基本台帳の最新の年まで）。東京都と札幌市・仙台市・さいたま市・千葉市・横浜市・川崎市・名古屋市・堺市・神戸市・広島市・北九州市・福岡市・富山市・豊田市・吹田市・尼崎市・函館市・水戸市・宇都宮市・川越市・柏市・福井市・岐阜市・豊中市・久留米市・大津市・旭川市・青森市・越谷市・金沢市・甲府市・奈良市・鳥取市・松江市・倉敷市・福山市・下関市は町丁別の住民基本台帳（pref_tokyo・sapporo・sendai・saitama・chiba・kanagawa_yokohama・kanagawa_kawasaki・nagoya・sakai・kobe・hiroshima・kitakyushu・fukuoka・toyama・toyota・suita・amagasaki・hakodate・mito・utsunomiya・saitama_kawagoe・kashiwa・fukui・gifu・toyonaka・kurume・otsu・asahikawa・aomori・koshigaya・kanazawa・kofu・nara・tottori・matsue・kurashiki・fukuyama・shimonoseki）の増減を使う
- `past_population.population_by_small_area`: 2015 年と 2020 年の国勢調査の人口と世帯数を、2020 年の町丁・字等の境界にそろえた表。2015 年の値は、2 つの年の境界の重なる面積と 2020 年の人口密度で配る
- `current_population.population_by_mesh_250m`: 250m メッシュ別の各年1月1日の人口。町丁・字等別の推計を、建物ごとの推計人口の割合でメッシュに配る
- `cancer_incidence.new_cases_by_city`: 市区町村別の、1 年に新しく診断されたがんの数（全部位・胃・大腸・結腸・肺）。都道府県の男女・年齢階級別の率（全国がん登録）を市区町村の男女・年齢階級別の人口に掛ける。10 人未満と人口 3 千人未満の市区町村は人数を出さない

手法と限界は各表の `.tabledoc.yml` と SQL の冒頭に書いています。

## 作り方

元の数字は Queria の [e_stat](https://github.com/queria-io/dataset-e-stat)・[ipss](https://github.com/queria-io/dataset-ipss)・[plateau](https://github.com/queria-io/dataset-plateau)・[gsi](https://github.com/queria-io/dataset-gsi)・[nlftp](https://github.com/queria-io/dataset-nlftp) データセットを
`profiles.yml` で読み取り専用で ATTACH して、`stg` のモデルで読みます。公表値・建物・想定区域の取得は e_stat・ipss・plateau・gsi・nlftp が行うので、ここでは取得しません。

```bash
uv sync
git clone https://github.com/queria-io/dataset-shared.git shared   # 初回のみ
scripts/build.sh   # dbt build → Queria へ公開
```

## ライセンス

このリポジトリのコードのライセンスは [FSL-1.1-MIT](LICENSE.md) です。自分や自社のために使う・動かす・直すのは自由で、同じものを他社向けのサービスとして提供することを禁じます。各バージョンは公開から 2 年たつと MIT License になります。データには適用されません。データの利用条件は、出典の説明を確認してください。
