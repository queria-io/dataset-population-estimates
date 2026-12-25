# 町丁・字等別の各年1月1日の人口（推計）

町丁・字等ごとの、2021 年から住民基本台帳の最新の年までの各年1月1日の人口と年齢区分別の人口の推計です。1 行が 1 つの町丁・字等と 1 つの年です。

令和2年国勢調査の町丁・字等の人口を起点に、住民基本台帳の市区町村の増減を配ります。町丁別の住民基本台帳がある地域（東京都と札幌市・仙台市・さいたま市・千葉市・横浜市・川崎市・名古屋市・堺市・神戸市・広島市・北九州市・福岡市・富山市・豊田市・吹田市・尼崎市・函館市・水戸市・宇都宮市・川越市・柏市・福井市・岐阜市・豊中市・久留米市・大津市・旭川市・青森市・越谷市・金沢市・甲府市・奈良市・鳥取市・松江市・倉敷市・福山市・下関市）は、町丁・字等の人口を町丁の住民基本台帳の増減で決めます。どちらで決めたかは estimation_method の列にあります。

0. 町丁の人口を、施設等の世帯（寮・病院・社会施設など）の人と一般世帯の人に分けます。施設等の世帯の人は、国勢調査の人口から一般世帯人員（e_stat.census.households_by_size_and_small_area）を引いて求めます。施設の入居者は入れ替わるので、施設等の世帯の人は 2020 年の男女・年齢のまま、どの年も同じ人数にします。1〜3 は一般世帯の人だけに当てます
1. 町丁の中の分布: 町丁・字等の 2020 年の男女・5 歳階級別の人口を、同じ市区町村の同じ生まれ年の人と同じ率で進めます（future_population.population_by_small_area と同じ計算）。2020 年 10 月 1 日からの経過に応じて、5 年ごとの値の間を線形に内分します
2. 市区町村の合計: 2020 年の町丁の一般世帯の人を市区町村（政令指定都市は区）ごとに足し、住民基本台帳（e_stat.resident_registry.population_by_age_and_city_annual、日本人住民と外国人住民の総計）のその年と 2021 年1月1日の比を、男女・5 歳階級ごとに掛けます
3. 1 の分布を 2 の合計に、市区町村・男女・階級ごとに同じ倍率で合わせます
4. 町丁別の住民基本台帳がある地域（東京都と札幌市・仙台市・さいたま市・千葉市・横浜市・川崎市・名古屋市・堺市・神戸市・広島市・北九州市・福岡市・富山市・豊田市・吹田市・尼崎市・函館市・水戸市・宇都宮市・川越市・柏市・福井市・岐阜市・豊中市・久留米市・大津市・旭川市・青森市・越谷市・金沢市・甲府市・奈良市・鳥取市・松江市・倉敷市・福山市・下関市。pref_tokyo・sapporo・sendai・saitama・chiba・kanagawa_yokohama・kanagawa_kawasaki・nagoya・sakai・kobe・hiroshima・kitakyushu・fukuoka・toyama・toyota・suita・amagasaki・hakodate・mito・utsunomiya・saitama_kawagoe・kashiwa・fukui・gifu・toyonaka・kurume・otsu・asahikawa・aomori・koshigaya・kanazawa・kofu・nara・tottori・matsue・kurashiki・fukuyama・shimonoseki の stats.town_population）では、町丁・字等の人口を 2020 年の人口 × 住民基本台帳の町丁のその年 ÷ 2021 年1月1日 にします（estimation_method = 'town_registry'）。住民基本台帳の町丁には国勢調査のコードが無いので、区市町村ごとに名前を正規化して照合します。国勢調査が丁目をまとめて1つにしている町丁・字等には、住民基本台帳のその町の丁目の和を当てます。国勢調査が住民基本台帳の町を小字や区に分けている町丁・字等には、その町の増減を当てます。住民基本台帳は各年の1月1日に最も近い時点を使います（東京都・札幌市・仙台市・さいたま市・名古屋市・豊田市・水戸市・川越市・福井市・豊中市・久留米市・旭川市・青森市・越谷市・金沢市は1月1日、千葉市・横浜市・川崎市・堺市・神戸市・広島市・富山市・吹田市・函館市・甲府市・鳥取市・松江市・倉敷市・下関市は 12 月末、北九州市・尼崎市・福山市は3月末、奈良市は4月1日、福岡市は 2023 年までは 12 月末、2024 年からは 9 月末、宇都宮市は 2022 年までは3月末、2023 年からは 12 月末、柏市は 2021 年は3月末、2022 年からは 12 月末、岐阜市は前年の 10 月1日、大津市は 2024 年までは3月末、2025 年からは前年の 9 月末）。1月1日とのずれのうち区の合計の動きは、次の倍率で市区町村の合計に合わせるときに消えます。その年に照合できない町丁・字等（町名が変わった町丁や、住民基本台帳の公開がその年まで無い地域）は、最後に照合できた年の値を、0〜3 の値の伸び（その年 ÷ 最後に照合できた年）で延ばします（estimation_method = 'town_registry_extended'）。一度も照合できなかった町丁・字等は 0〜3 の値のままにし（estimation_method = 'cohort'）、市区町村の合計が 0〜3 の合計と同じになるよう、市区町村ごとに同じ倍率で合わせます。男女・年齢の割合は 0〜3 のままです。この地域では、施設等の世帯の人も町丁・字等の人口と同じ倍率で動きます

値は国勢調査の水準です。住民基本台帳の人数ではなく、増減の割合だけを使っています。国勢調査と住民基本台帳では、住所を届けずに住む人や学生などの数え方が違うので、市区町村の合計は住民基本台帳の人口と一致しません。

精度: 同じ手法で平成27年国勢調査の町丁・字等（e_stat.census.population_by_age_and_small_area_2015）から 2020 年 10 月 1 日を推計し、令和2年国勢調査の町丁・字等と比べました。市区町村の合計には住民基本台帳の 2016 年と 2021 年の1月1日の比を使っています。生まれ年ごとに進める率も住民基本台帳から取りました。この率は市区町村の同じ男女・階級の町丁にすべて同じ値で掛かるので、3 で合計に合わせた後の分布は率の取り方によりません。両年でコードが同じで秘匿の無い 196,401 町丁・字等（1,887 市区町村）での結果です。2015 年の人口には、年齢の分かる人の合計を使っています。WAPE は町丁ごとの誤差の絶対値の合計を、実際の人口の合計で割った値です。相関は 2015 年からの増減率の相関で、2015 年に 100 人以上の町丁・字等で測っています。

| 方法 | WAPE | 増減率の相関 | (b) より誤差の小さい市区町村 |
|---|---|---|---|
| この推計 | 5.54% | 0.504 | 1,488 / 1,887 |
| この推計で、町丁別の住民基本台帳を使わない（0〜3 だけ） | 6.47% | 0.327 | 1,450 / 1,887 |
| 0〜3 だけで、施設等の世帯の人も年をとらせる | 6.51% | 0.315 | 1,355 / 1,887 |
| (a) 2015 年のまま | 7.76% | なし | 284 / 1,887 |
| (b) 市区町村の増減率を全町丁に一律に掛ける | 6.85% | 0.261 | − |

4 は、町丁別の住民基本台帳の 2016 年と 2021 年の1月1日（千葉市・横浜市・川崎市・堺市・神戸市・広島市・福岡市・富山市・吹田市・函館市・甲府市・鳥取市・松江市・倉敷市・下関市は前年の 12 月末、北九州市・尼崎市・宇都宮市・柏市・大津市・福山市は 3 月末、奈良市は4月1日、岐阜市は前年の 10 月1日、水戸市の 2016 年は 4 月1日）の人口で当てました。千葉市の 2015 年 12 月末は花見川区の町丁の名前の書き方が 2018 年以降と違うので、そろえてから照合しました。両年で名前を照合できた町丁・字等は、東京都で 5,264 のうち 5,190、札幌市で 5,205 のうち 5,199、仙台市で 895 のうち 889、さいたま市で 635 のうち 634、千葉市で 495 のうち 495、横浜市で 1,593 のうち 1,571、川崎市で 624 のうち 619、名古屋市で 3,768 のうち 3,754、堺市で 886 のうち 886、神戸市で 2,562 のうち 2,500、広島市で 1,003 のうち 1,000、北九州市で 1,411 のうち 1,411、福岡市で 1,050 のうち 1,038、富山市で 1,358 のうち 1,290、豊田市で 916 のうち 902、吹田市で 184 のうち 183、尼崎市で 377 のうち 376、函館市で 193 のうち 193、水戸市で 232 のうち 232、宇都宮市で 490 のうち 488、川越市で 230 のうち 230、柏市で 263 のうち 261、福井市で 679 のうち 679、岐阜市で 1,899 のうち 1,890、豊中市で 311 のうち 295、久留米市で 270 のうち 269、大津市で 442 のうち 418、旭川市で 1,989 のうち 1,902、青森市で 473 のうち 456、越谷市で 192 のうち 192、金沢市で 786 のうち 765、甲府市で 221 のうち 221、奈良市で 579 のうち 577、鳥取市で 623 のうち 618、松江市で 245 のうち 245、倉敷市で 539 のうち 539、福山市で 443 のうち 438、下関市で 682 のうち 640 です。区分ごとの結果は次のとおりです。

| 区分 | 人口の決め方 | 町丁・字等 | この推計の WAPE | 0〜3 だけの WAPE | (b) の WAPE | (b) より誤差の小さい市区町村 |
|---|---|---|---|---|---|---|
| 東京都の特別区 | 町丁別の住民基本台帳 | 3,034 | 3.44% | 5.65% | 5.78% | 23 / 23 |
| 東京都のその他の市町村 | 町丁別の住民基本台帳 | 2,230 | 3.46% | 5.63% | 5.94% | 34 / 39 |
| 札幌市の区 | 町丁別の住民基本台帳 | 5,205 | 3.82% | 8.16% | 8.26% | 10 / 10 |
| 仙台市の区 | 町丁別の住民基本台帳 | 895 | 4.79% | 8.72% | 8.59% | 5 / 5 |
| さいたま市の区 | 町丁別の住民基本台帳 | 635 | 3.74% | 5.65% | 5.94% | 9 / 10 |
| 千葉市の区 | 町丁別の住民基本台帳 | 495 | 2.91% | 6.51% | 6.90% | 6 / 6 |
| 横浜市の区 | 町丁別の住民基本台帳 | 1,593 | 2.61% | 4.42% | 4.65% | 17 / 18 |
| 川崎市の区 | 町丁別の住民基本台帳 | 624 | 4.78% | 7.43% | 7.47% | 7 / 7 |
| 名古屋市の区 | 町丁別の住民基本台帳 | 3,768 | 5.87% | 9.26% | 9.39% | 16 / 16 |
| 堺市の区 | 町丁別の住民基本台帳 | 886 | 2.50% | 5.40% | 5.72% | 7 / 7 |
| 神戸市の区 | 町丁別の住民基本台帳 | 2,562 | 3.90% | 7.38% | 7.53% | 9 / 9 |
| 広島市の区 | 町丁別の住民基本台帳 | 1,003 | 2.87% | 6.12% | 6.42% | 8 / 8 |
| 北九州市の区 | 町丁別の住民基本台帳 | 1,411 | 3.99% | 8.03% | 8.25% | 7 / 7 |
| 福岡市の区 | 町丁別の住民基本台帳 | 1,050 | 3.67% | 7.28% | 7.57% | 7 / 7 |
| 富山市 | 町丁別の住民基本台帳 | 1,358 | 4.12% | 8.03% | 8.52% | 1 / 1 |
| 豊田市 | 町丁別の住民基本台帳 | 916 | 4.77% | 7.13% | 7.17% | 1 / 1 |
| 吹田市 | 町丁別の住民基本台帳 | 184 | 2.94% | 7.15% | 7.53% | 1 / 1 |
| 尼崎市 | 町丁別の住民基本台帳 | 377 | 5.60% | 7.20% | 7.66% | 1 / 1 |
| 函館市 | 町丁別の住民基本台帳 | 193 | 1.75% | 4.42% | 4.73% | 1 / 1 |
| 水戸市 | 町丁別の住民基本台帳 | 232 | 3.70% | 6.29% | 6.80% | 1 / 1 |
| 宇都宮市 | 町丁別の住民基本台帳 | 490 | 3.12% | 5.80% | 5.91% | 1 / 1 |
| 川越市 | 町丁別の住民基本台帳 | 230 | 2.76% | 5.14% | 5.16% | 1 / 1 |
| 柏市 | 町丁別の住民基本台帳 | 263 | 3.90% | 8.27% | 8.97% | 1 / 1 |
| 福井市 | 町丁別の住民基本台帳 | 679 | 4.92% | 7.20% | 8.13% | 1 / 1 |
| 岐阜市 | 町丁別の住民基本台帳 | 1,899 | 5.44% | 9.02% | 9.89% | 1 / 1 |
| 豊中市 | 町丁別の住民基本台帳 | 311 | 2.29% | 6.15% | 6.06% | 1 / 1 |
| 久留米市 | 町丁別の住民基本台帳 | 270 | 3.88% | 6.43% | 6.77% | 1 / 1 |
| 大津市 | 町丁別の住民基本台帳 | 442 | 3.68% | 6.88% | 7.96% | 1 / 1 |
| 旭川市 | 町丁別の住民基本台帳 | 1,989 | 5.14% | 8.55% | 8.37% | 1 / 1 |
| 青森市 | 町丁別の住民基本台帳 | 473 | 3.47% | 6.06% | 6.37% | 1 / 1 |
| 越谷市 | 町丁別の住民基本台帳 | 192 | 2.29% | 7.34% | 7.90% | 1 / 1 |
| 金沢市 | 町丁別の住民基本台帳 | 786 | 3.69% | 6.79% | 7.47% | 1 / 1 |
| 甲府市 | 町丁別の住民基本台帳 | 221 | 3.69% | 6.52% | 7.13% | 1 / 1 |
| 奈良市 | 町丁別の住民基本台帳 | 579 | 3.27% | 7.09% | 7.31% | 1 / 1 |
| 鳥取市 | 町丁別の住民基本台帳 | 623 | 3.91% | 6.87% | 7.47% | 1 / 1 |
| 松江市 | 町丁別の住民基本台帳 | 245 | 4.29% | 6.75% | 7.57% | 1 / 1 |
| 倉敷市 | 町丁別の住民基本台帳 | 539 | 5.93% | 7.60% | 8.58% | 1 / 1 |
| 福山市 | 町丁別の住民基本台帳 | 443 | 2.96% | 5.49% | 6.06% | 1 / 1 |
| 下関市 | 町丁別の住民基本台帳 | 682 | 3.37% | 7.48% | 8.10% | 1 / 1 |
| その他の政令指定都市の区 | 0〜3 | 11,652 | 6.32% | 6.32% | 6.55% | 47 / 65 |
| 埼玉・千葉・神奈川・愛知・京都・大阪・兵庫・奈良のその他の市区町村 | 0〜3 | 35,441 | 6.22% | 6.22% | 6.57% | 269 / 335 |
| その他の道県の市区町村 | 0〜3 | 109,301 | 6.67% | 6.67% | 7.19% | 982 / 1,290 |

自治体が公開した町丁別の住民基本台帳の人口（area_profile.profile.indicators_by_small_area の registry_population、2021 年以降の時点）とも比べました。町丁の対応づけが崩れている市区町村（町丁の合計が国勢調査の 0.8 倍未満か 1.25 倍超）を除いた 56 市区町村・3,129 町丁・字等で、WAPE はこの推計が 9.67%、(b) が 9.68%、2020 年のままが 10.02% でした。住民基本台帳と国勢調査の町丁の対応の揺れが、2020 年からの増減より大きいので、この比較では手法の差がほとんど出ません。

推計の限界:
- 町丁別の住民基本台帳を使う地域では、名前を一度も照合できない町丁・字等は 0〜3 の値のままです。途中の年から照合できなくなった町丁・字等（町名の変更・住居表示の実施で名前が変わった町丁など）は、最後に照合できた年の値を延ばします。2026 年の値を 1〜3 年前の値から延ばして、2026 年の町丁の住民基本台帳で決めた値と比べると、WAPE は 1 年で 1.62%、2 年で 2.74%、3 年で 3.53% でした（0〜3 の値は 4.96%）。2021〜2026 年に照合できた人口は、東京都で 99.4〜99.7%、札幌市で 99.9%、仙台市で 98.5%、さいたま市で 99.9% 超、千葉市で 100%、横浜市で 99.8%、川崎市で 98.5〜99.2%、名古屋市で 99.2〜99.7%、堺市で 99.8%、神戸市で 98.8%、広島市で 99.8〜99.9%、北九州市で 99.9〜100%、福岡市で 97.9〜99.4%、富山市で 96.2%、豊田市で 98.7%、吹田市と尼崎市で 99.9% 超、函館市・水戸市・柏市・福井市で 100%、宇都宮市で 99.0%、川越市で 99.9% 超、岐阜市で 99.3%、豊中市で 96.6%、久留米市で 99.9% 超、大津市で 98.1%、旭川市で 99.0%、青森市で 98.5%、越谷市・甲府市・倉敷市で 100%、金沢市・福山市・下関市で 99.6%、奈良市で 99.9%、鳥取市で 99.7%、松江市で 99.9% 超です（途中の年から照合できなくなり、値を延ばした町丁・字等を含みます）。大津市の 2021 年までの住民基本台帳には小さい町丁を近隣と合算した行があり、その町丁は照合できません。福岡市の住民基本台帳は日本人だけの人口ですが、使うのは増減の比だけです。町丁の年齢別の人口は住民基本台帳に無いので、男女・年齢の割合は 0〜3 のままです
- 町丁別の住民基本台帳を使わない地域では、町丁の中の人の動き（転入・転出・死亡）は、市区町村の同じ年齢の人と同じだと仮定します。新しい住宅地やマンションの開発、施設の開所・閉所は入りません
- 施設等の世帯の人の年齢の内訳は小地域集計に無いので、町丁の男女・年齢の割合と同じだと仮定します。施設の開所・閉所は入りません
- 町丁の 2020 年の人口と年齢の割合、秘匿の町丁・字等、福島県の浜通りの 13 市町村の扱いは future_population.population_by_small_area と同じです
- 住民基本台帳にその年か 2021 年の行が無い市区町村（2024 年に区を再編した浜松市の区など）は、名前がその前に付く市の率を使い、それも無ければ都道府県の率を使います
- 住民基本台帳の年齢別の人口には、外国人住民の内訳が非公表の市区町村の外国人と、年齢不詳の人が入っていません

各年1月1日の人口は、市区町村ごとに合計すると、国勢調査の 2020 年の一般世帯の人に住民基本台帳の増減の割合を掛け、施設等の世帯の人を足した値に一致します。

## English

Estimates of the population and the population by age group of each town and block area on January 1 of each year, from 2021 to the latest year of the Basic Resident Register. Each row is one town and block area in one year.

Starting from the population of each town and block area in the 2020 Population Census, the change in each municipality in the Basic Resident Register is distributed to its town and block areas. In areas with a town-level Basic Resident Register (Tokyo, and the cities of Sapporo, Sendai, Saitama, Chiba, Yokohama, Kawasaki, Nagoya, Sakai, Kobe, Hiroshima, Kitakyushu, Fukuoka, Toyama, Toyota, Suita, Amagasaki, Hakodate, Mito, Utsunomiya, Kawagoe, Kashiwa, Fukui, Gifu, Toyonaka, Kurume, Otsu, Asahikawa, Aomori, Koshigaya, Kanazawa, Kofu, Nara, Tottori, Matsue, Kurashiki, Fukuyama and Shimonoseki), the population of each area follows the change of its town in the register. The column estimation_method shows which was used.

0. The population of each town and block area is split into people in institutional households (dormitories, hospitals, social welfare facilities and similar) and people in private households. People in institutional households are the census population minus the members of private households (e_stat.census.households_by_size_and_small_area). Residents of institutions are replaced over time, so people in institutional households keep their 2020 sex and age and stay the same number every year. Steps 1 to 3 apply only to people in private households
1. Distribution within a municipality: the 2020 population of each town and block area by sex and 5-year age group is advanced at the same rate as people of the same birth cohort in the same municipality (the same calculation as future_population.population_by_small_area). Values between the 5-year steps are interpolated linearly by the time elapsed since October 1, 2020
2. Municipality total: the 2020 people in private households of the town and block areas are summed for each municipality (each ward in designated cities), and multiplied, for each sex and 5-year age group, by the ratio between that year and January 1, 2021 in the Basic Resident Register (e_stat.resident_registry.population_by_age_and_city_annual, total of Japanese and foreign residents)
3. The distribution in step 1 is scaled to the totals in step 2 by the same factor for each municipality, sex and age group

4. In areas with a town-level Basic Resident Register (Tokyo, and the cities of Sapporo, Sendai, Saitama, Chiba, Yokohama, Kawasaki, Nagoya, Sakai, Kobe, Hiroshima, Kitakyushu, Fukuoka, Toyama, Toyota, Suita, Amagasaki, Hakodate, Mito, Utsunomiya, Kawagoe, Kashiwa, Fukui, Gifu, Toyonaka, Kurume, Otsu, Asahikawa, Aomori, Koshigaya, Kanazawa, Kofu, Nara, Tottori, Matsue, Kurashiki, Fukuyama and Shimonoseki; stats.town_population of pref_tokyo, sapporo, sendai, saitama, chiba, kanagawa_yokohama, kanagawa_kawasaki, nagoya, sakai, kobe, hiroshima, kitakyushu, fukuoka, toyama, toyota, suita, amagasaki, hakodate, mito, utsunomiya, saitama_kawagoe, kashiwa, fukui, gifu, toyonaka, kurume, otsu, asahikawa, aomori, koshigaya, kanazawa, kofu, nara, tottori, matsue, kurashiki, fukuyama and shimonoseki), the population of a town and block area is its 2020 population multiplied by the ratio between that year and January 1, 2021 of the matching town in the register (estimation_method = 'town_registry'). The register's towns have no census code, so names are normalized and matched within each municipality. A census area that combines several chome of a town gets the sum of those chome in the register. A census area that splits a town of the register into smaller areas gets the change of that town. The register date nearest to January 1 of each year is used (January 1 for Tokyo, Sapporo, Sendai, Saitama, Nagoya, Toyota, Mito, Kawagoe, Fukui, Toyonaka, Kurume, Asahikawa, Aomori, Koshigaya and Kanazawa; end of December for Chiba, Yokohama, Kawasaki, Sakai, Kobe, Hiroshima, Toyama, Suita, Hakodate, Kofu, Tottori, Matsue, Kurashiki and Shimonoseki; end of March for Kitakyushu, Amagasaki and Fukuyama; April 1 for Nara; end of December until 2023 and end of September from 2024 for Fukuoka; end of March until 2022 and end of December from 2023 for Utsunomiya; end of March for 2021 and end of December from 2022 for Kashiwa; October 1 of the previous year for Gifu; end of March until 2024 and end of September of the previous year from 2025 for Otsu). The part of that gap that moves the ward total disappears when the municipality total is matched by the factor below. An area that cannot be matched in a year (a renamed town, or a register not published up to that year) extends its value in the last matched year by the growth of steps 0 to 3 from that year (estimation_method = 'town_registry_extended'). Areas that were never matched keep the values of steps 0 to 3 (estimation_method = 'cohort'), and all areas of the municipality are scaled by the same factor so that the municipality total equals that of steps 0 to 3. The shares of sex and age are those of steps 0 to 3. In these areas, people in institutional households change by the same factor as the rest of the area

The values are at the level of the Population Census. Only the rate of change of the Basic Resident Register is used, not its counts. The census and the register count some people differently, such as people living without registering their address and students, so the municipality totals do not match the register.

Accuracy: with the same method, the population on October 1, 2020 was estimated from the town and block areas of the 2015 Population Census (e_stat.census.population_by_age_and_small_area_2015) and compared with the town and block areas of the 2020 Population Census. The municipality totals use the ratio between January 1, 2016 and January 1, 2021 in the Basic Resident Register. The cohort rates also came from the register. The same rate applies to every area of a sex and age group in a municipality, so the distribution after scaling in step 3 does not depend on how the rates are obtained. The results cover the 196,401 town and block areas (1,887 municipalities) whose code is the same in both years and whose figures are not suppressed. The 2015 population is the sum of people whose age is known. WAPE is the sum of the absolute errors of the town and block areas divided by the sum of their actual population. The correlation is that of the rate of change from 2015, measured on town and block areas with 100 or more people in 2015.

| Method | WAPE | Correlation of change | Municipalities with smaller error than (b) |
|---|---|---|---|
| This estimate | 5.54% | 0.504 | 1,488 / 1,887 |
| This estimate without the town-level register (steps 0 to 3 only) | 6.47% | 0.327 | 1,450 / 1,887 |
| Steps 0 to 3 only, with people in institutional households also aged | 6.51% | 0.315 | 1,355 / 1,887 |
| (a) Keep the 2015 value | 7.76% | none | 284 / 1,887 |
| (b) Apply the municipality's rate of change to all its areas | 6.85% | 0.261 | − |

Step 4 used the town-level register population on January 1, 2016 and 2021 (end of the previous December for Chiba, Yokohama, Kawasaki, Sakai, Kobe, Hiroshima, Fukuoka, Toyama, Suita, Hakodate, Kofu, Tottori, Matsue, Kurashiki and Shimonoseki, end of March for Kitakyushu, Amagasaki, Utsunomiya, Kashiwa, Otsu and Fukuyama, April 1 for Nara, October 1 of the previous year for Gifu, and April 1 for Mito in 2016). At the end of December 2015 the town names of Hanamigawa Ward in Chiba are written differently from 2018 onward, so they were aligned before matching. The areas matched by name in both years were 5,190 of 5,264 in Tokyo, 5,199 of 5,205 in Sapporo, 889 of 895 in Sendai, 634 of 635 in Saitama, 495 of 495 in Chiba, 1,571 of 1,593 in Yokohama, 619 of 624 in Kawasaki, 3,754 of 3,768 in Nagoya, 886 of 886 in Sakai, 2,500 of 2,562 in Kobe, 1,000 of 1,003 in Hiroshima, 1,411 of 1,411 in Kitakyushu, 1,038 of 1,050 in Fukuoka, 1,290 of 1,358 in Toyama, 902 of 916 in Toyota, 183 of 184 in Suita, 376 of 377 in Amagasaki, 193 of 193 in Hakodate, 232 of 232 in Mito, 488 of 490 in Utsunomiya, 230 of 230 in Kawagoe, 261 of 263 in Kashiwa, 679 of 679 in Fukui, 1,890 of 1,899 in Gifu, 295 of 311 in Toyonaka, 269 of 270 in Kurume, 418 of 442 in Otsu, 1,902 of 1,989 in Asahikawa, 456 of 473 in Aomori, 192 of 192 in Koshigaya, 765 of 786 in Kanazawa, 221 of 221 in Kofu, 577 of 579 in Nara, 618 of 623 in Tottori, 245 of 245 in Matsue, 539 of 539 in Kurashiki, 438 of 443 in Fukuyama and 640 of 682 in Shimonoseki. The results by group are:

| Group | Population from | Areas | WAPE of this estimate | WAPE of steps 0 to 3 only | WAPE of (b) | Municipalities with smaller error than (b) |
|---|---|---|---|---|---|---|
| Special wards of Tokyo | Town-level register | 3,034 | 3.44% | 5.65% | 5.78% | 23 / 23 |
| Other municipalities in Tokyo | Town-level register | 2,230 | 3.46% | 5.63% | 5.94% | 34 / 39 |
| Wards of Sapporo | Town-level register | 5,205 | 3.82% | 8.16% | 8.26% | 10 / 10 |
| Wards of Sendai | Town-level register | 895 | 4.79% | 8.72% | 8.59% | 5 / 5 |
| Wards of Saitama | Town-level register | 635 | 3.74% | 5.65% | 5.94% | 9 / 10 |
| Wards of Chiba | Town-level register | 495 | 2.91% | 6.51% | 6.90% | 6 / 6 |
| Wards of Yokohama | Town-level register | 1,593 | 2.61% | 4.42% | 4.65% | 17 / 18 |
| Wards of Kawasaki | Town-level register | 624 | 4.78% | 7.43% | 7.47% | 7 / 7 |
| Wards of Nagoya | Town-level register | 3,768 | 5.87% | 9.26% | 9.39% | 16 / 16 |
| Wards of Sakai | Town-level register | 886 | 2.50% | 5.40% | 5.72% | 7 / 7 |
| Wards of Kobe | Town-level register | 2,562 | 3.90% | 7.38% | 7.53% | 9 / 9 |
| Wards of Hiroshima | Town-level register | 1,003 | 2.87% | 6.12% | 6.42% | 8 / 8 |
| Wards of Kitakyushu | Town-level register | 1,411 | 3.99% | 8.03% | 8.25% | 7 / 7 |
| Wards of Fukuoka | Town-level register | 1,050 | 3.67% | 7.28% | 7.57% | 7 / 7 |
| Toyama | Town-level register | 1,358 | 4.12% | 8.03% | 8.52% | 1 / 1 |
| Toyota | Town-level register | 916 | 4.77% | 7.13% | 7.17% | 1 / 1 |
| Suita | Town-level register | 184 | 2.94% | 7.15% | 7.53% | 1 / 1 |
| Amagasaki | Town-level register | 377 | 5.60% | 7.20% | 7.66% | 1 / 1 |
| Hakodate | Town-level register | 193 | 1.75% | 4.42% | 4.73% | 1 / 1 |
| Mito | Town-level register | 232 | 3.70% | 6.29% | 6.80% | 1 / 1 |
| Utsunomiya | Town-level register | 490 | 3.12% | 5.80% | 5.91% | 1 / 1 |
| Kawagoe | Town-level register | 230 | 2.76% | 5.14% | 5.16% | 1 / 1 |
| Kashiwa | Town-level register | 263 | 3.90% | 8.27% | 8.97% | 1 / 1 |
| Fukui | Town-level register | 679 | 4.92% | 7.20% | 8.13% | 1 / 1 |
| Gifu | Town-level register | 1,899 | 5.44% | 9.02% | 9.89% | 1 / 1 |
| Toyonaka | Town-level register | 311 | 2.29% | 6.15% | 6.06% | 1 / 1 |
| Kurume | Town-level register | 270 | 3.88% | 6.43% | 6.77% | 1 / 1 |
| Otsu | Town-level register | 442 | 3.68% | 6.88% | 7.96% | 1 / 1 |
| Asahikawa | Town-level register | 1,989 | 5.14% | 8.55% | 8.37% | 1 / 1 |
| Aomori | Town-level register | 473 | 3.47% | 6.06% | 6.37% | 1 / 1 |
| Koshigaya | Town-level register | 192 | 2.29% | 7.34% | 7.90% | 1 / 1 |
| Kanazawa | Town-level register | 786 | 3.69% | 6.79% | 7.47% | 1 / 1 |
| Kofu | Town-level register | 221 | 3.69% | 6.52% | 7.13% | 1 / 1 |
| Nara | Town-level register | 579 | 3.27% | 7.09% | 7.31% | 1 / 1 |
| Tottori | Town-level register | 623 | 3.91% | 6.87% | 7.47% | 1 / 1 |
| Matsue | Town-level register | 245 | 4.29% | 6.75% | 7.57% | 1 / 1 |
| Kurashiki | Town-level register | 539 | 5.93% | 7.60% | 8.58% | 1 / 1 |
| Fukuyama | Town-level register | 443 | 2.96% | 5.49% | 6.06% | 1 / 1 |
| Shimonoseki | Town-level register | 682 | 3.37% | 7.48% | 8.10% | 1 / 1 |
| Wards of the other designated cities | Steps 0 to 3 | 11,652 | 6.32% | 6.32% | 6.55% | 47 / 65 |
| Other municipalities in Saitama, Chiba, Kanagawa, Aichi, Kyoto, Osaka, Hyogo and Nara | Steps 0 to 3 | 35,441 | 6.22% | 6.22% | 6.57% | 269 / 335 |
| Municipalities in the other prefectures | Steps 0 to 3 | 109,301 | 6.67% | 6.67% | 7.19% | 982 / 1,290 |

The estimate was also compared with the town-level Basic Resident Register population that municipalities publish (registry_population in area_profile.profile.indicators_by_small_area, dates from 2021). Excluding municipalities whose town mapping is broken (the town total is below 0.8 or above 1.25 times the census), on 3,129 areas in 56 municipalities the WAPE was 9.67% for this estimate, 9.68% for (b) and 10.02% for the 2020 value. The mismatch between the register and the census areas is larger than the change since 2020, so this comparison shows almost no difference between the methods.

Limits of the estimate:
- In areas with a town-level register, areas whose names can never be matched keep the values of steps 0 to 3. Areas that stop matching in a later year (such as towns renamed or re-addressed) extend the value of the last matched year. Extending values from 1, 2 and 3 years earlier to 2026 and comparing them with the values based on the 2026 town-level register gave a WAPE of 1.62%, 2.74% and 3.53% (4.96% for steps 0 to 3). From 2021 to 2026 the matched share of the population is 99.4% to 99.7% in Tokyo, 99.9% in Sapporo, 98.5% in Sendai, over 99.9% in Saitama, 100% in Chiba, 99.8% in Yokohama, 98.5% to 99.2% in Kawasaki, 99.2% to 99.7% in Nagoya, 99.8% in Sakai, 98.8% in Kobe, 99.8% to 99.9% in Hiroshima, 99.9% to 100% in Kitakyushu, 97.9% to 99.4% in Fukuoka, 96.2% in Toyama, 98.7% in Toyota, over 99.9% in Suita and Amagasaki, 100% in Hakodate, Mito, Kashiwa and Fukui, 99.0% in Utsunomiya, over 99.9% in Kawagoe, 99.3% in Gifu, 96.6% in Toyonaka, over 99.9% in Kurume, 98.1% in Otsu, 99.0% in Asahikawa, 98.5% in Aomori, 100% in Koshigaya, Kofu and Kurashiki, 99.6% in Kanazawa, Fukuyama and Shimonoseki, 99.9% in Nara, 99.7% in Tottori and over 99.9% in Matsue (including areas that stopped matching in a later year and have extended values). Up to 2021 the register of Otsu combines some small towns with a neighbor in one row, and those towns cannot be matched. The register of Fukuoka counts Japanese residents only, but only its ratio of change is used. The register has no town-level age breakdown, so the shares of sex and age are those of steps 0 to 3
- In areas without a town-level register, movement of people within a town (moving in, moving out, deaths) is assumed to be the same as for people of the same age in the municipality. Development of new housing or apartment buildings and the opening or closing of facilities are not included
- The small area tabulations have no age breakdown of people in institutional households, so they are assumed to have the same sex and age shares as the area. The opening or closing of institutions is not included
- The 2020 population and age shares of each area, suppressed areas, and the 13 municipalities of the Hamadori area of Fukushima Prefecture are handled as in future_population.population_by_small_area
- For a municipality with no row in the Basic Resident Register for that year or for 2021 (such as the wards of Hamamatsu, which were reorganized in 2024), the rate of the city whose name precedes it is used, and otherwise the rate of the prefecture
- The population by age in the Basic Resident Register leaves out foreign residents in municipalities that do not publish their breakdown, and people of unknown age

For the population on January 1 of each year, the total for each municipality matches the 2020 census population in private households multiplied by the rate of change in the Basic Resident Register, plus the people in institutional households.
