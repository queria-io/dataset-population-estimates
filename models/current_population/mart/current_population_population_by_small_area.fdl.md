---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: current_population.population_by_small_area
title:
  ja: 町丁・字等別の各年1月1日の人口（推計）
  en: Estimated population on January 1 of each year by town and block area
description:
  ja: '町丁・字等ごとの、2021 年から住民基本台帳の最新の年までの各年1月1日の人口と年齢区分別の人口の推計です。1 行が 1 つの町丁・字等と 1 つの年です。


    - 令和2年と令和7年の国勢調査の人口に合わせ、国勢調査の間の年と令和7年より後の年を、住民基本台帳の増減で決めます

    - 値は国勢調査の水準です。住民基本台帳の人数ではなく、増減だけを使っています

    - 町丁・字等の境界と名前は令和2年国勢調査のものです

    - 町丁別の住民基本台帳を使わない地域では、町丁の中の人の動き（転入・転出・死亡）は、市区町村の同じ年齢の人と同じだと仮定します。2025 年 10 月より後の住宅地やマンションの開発、施設の開所・閉所は入りません

    - 住民基本台帳の年齢別の人口には、外国人住民の内訳が非公表の市区町村の外国人と、年齢不詳の人が入っていません


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Estimates of the population and the population by age group of each town and
    block area on January 1 of each year, from 2021 to the latest year of the Basic
    Resident Register. Each row is one town and block area in one year.


    - Values are fitted to the 2020 and 2025 Population Censuses. Years between the
    censuses and after 2025 are set by the change in the Basic Resident Register

    - Values are at the census level. Only the change over time is taken from the
    Basic Resident Register, not its counts

    - Boundaries and names of town and block areas are those of the 2020 Population
    Census

    - In areas without a town-level register, movement of people within a town (moving
    in, moving out, deaths) is assumed to be the same as for people of the same age
    in the municipality. Development of new housing or apartment buildings and the
    opening or closing of facilities after October 2025 are not included

    - The population by age in the Basic Resident Register leaves out foreign residents
    in municipalities that do not publish their breakdown, and people of unknown age


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- key_code
- year
topics:
- 推計
- 人口
- 住民基本台帳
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
- name: reference_date
  title:
    ja: 時点（各年1月1日）
    en: As of (January 1 of each year)
- name: estimation_method
  title:
    ja: 人口の決め方
    en: How population is determined
  description:
    ja: town_registry（町丁別の住民基本台帳の増減。東京都・札幌市・仙台市・さいたま市・千葉市・横浜市・川崎市・名古屋市・堺市・神戸市・広島市・北九州市・福岡市・富山市・豊田市・吹田市・尼崎市・函館市・水戸市・宇都宮市・川越市・柏市・福井市・岐阜市・豊中市・久留米市・大津市・旭川市・青森市・越谷市・金沢市・甲府市・奈良市・鳥取市・松江市・倉敷市・福山市・下関市）/
      town_registry_extended（その年に町丁を照合できないので、最後に照合できた年の値を延ばした値）/ cohort（市区町村の住民基本台帳の増減をコーホートで配った値）
    en: town_registry (changes in the Basic Resident Register by town block. Tokyo,
      Sapporo, Sendai, Saitama, Chiba, Yokohama, Kawasaki, Nagoya, Sakai, Kobe, Hiroshima,
      Kitakyushu, Fukuoka, Toyama, Toyota, Suita, Amagasaki, Hakodate, Mito, Utsunomiya,
      Kawagoe, Kashiwa, Fukui, Gifu, Toyonaka, Kurume, Otsu, Asahikawa, Aomori, Koshigaya,
      Kanazawa, Kofu, Nara, Tottori, Matsue, Kurashiki, Fukuyama, Shimonoseki) / town_registry_extended
      (value extended from the last year that could be matched, because the town block
      cannot be matched in that year) / cohort (value obtained by distributing the
      municipality's Basic Resident Register changes by cohort)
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
- name: population_2025
  title:
    ja: 2025年の人口（人、推計）
    en: Population in 2025 (persons, estimate)
  description:
    ja: 令和7年国勢調査の人口を、令和2年の町丁・字等に移した値。境界・名前・コードが変わらない町丁・字等では国勢調査の人口に近い値で、市区町村の合計は国勢調査と一致する
    en: Population of the 2025 (Reiwa 7) Population Census moved to the town and block
      areas of 2020. Where the boundary, name and code did not change it is close
      to the census population, and municipality totals match the census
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
# 町丁・字等別の各年1月1日の人口（推計）

町丁・字等ごとの、2021 年から住民基本台帳の最新の年までの各年1月1日の人口と年齢区分別の人口の推計です。1 行が 1 つの町丁・字等と 1 つの年です。

令和2年（2020 年）と令和7年（2025 年）の国勢調査の町丁・字等の人口に合わせます。国勢調査の間の年と、令和7年より後の年は、住民基本台帳の増減で決めます。町丁・字等の境界と名前は令和2年国勢調査のものです。

住民基本台帳の増減は、市区町村の値を町丁・字等に配って使います。町丁別の住民基本台帳がある地域（東京都と札幌市・仙台市・さいたま市・千葉市・横浜市・川崎市・名古屋市・堺市・神戸市・広島市・北九州市・福岡市・富山市・豊田市・吹田市・尼崎市・函館市・水戸市・宇都宮市・川越市・柏市・福井市・岐阜市・豊中市・久留米市・大津市・旭川市・青森市・越谷市・金沢市・甲府市・奈良市・鳥取市・松江市・倉敷市・福山市・下関市）は、町丁の住民基本台帳の増減をそのまま使います。どちらで決めたかは estimation_method の列にあります。

2020 年の国勢調査から住民基本台帳の増減で進める手順（0〜4）と、2025 年の国勢調査に合わせる手順（5〜7）があります。

0. 町丁の人口を、施設等の世帯（寮・病院・社会施設など）の人と一般世帯の人に分けます。施設等の世帯の人は、国勢調査の人口から一般世帯人員（e_stat.census.households_by_size_and_small_area）を引いて求めます。施設の入居者は入れ替わるので、施設等の世帯の人は 2020 年の男女・年齢のまま、どの年も同じ人数にします。1〜3 は一般世帯の人だけに当てます
1. 町丁の中の分布: 町丁・字等の 2020 年の男女・5 歳階級別の人口を、同じ市区町村の同じ生まれ年の人と同じ率で進めます（future_population.population_by_small_area と同じ計算）。2020 年 10 月 1 日からの経過に応じて、5 年ごとの値の間を線形に内分します
2. 市区町村の合計: 2020 年の町丁の一般世帯の人を市区町村（政令指定都市は区）ごとに足し、住民基本台帳（e_stat.resident_registry.population_by_age_and_city_annual、日本人住民と外国人住民の総計）のその年と 2021 年1月1日の比を、男女・5 歳階級ごとに掛けます
3. 1 の分布を 2 の合計に、市区町村・男女・階級ごとに同じ倍率で合わせます
4. 町丁別の住民基本台帳がある地域（東京都と札幌市・仙台市・さいたま市・千葉市・横浜市・川崎市・名古屋市・堺市・神戸市・広島市・北九州市・福岡市・富山市・豊田市・吹田市・尼崎市・函館市・水戸市・宇都宮市・川越市・柏市・福井市・岐阜市・豊中市・久留米市・大津市・旭川市・青森市・越谷市・金沢市・甲府市・奈良市・鳥取市・松江市・倉敷市・福山市・下関市。pref_tokyo・sapporo・sendai・saitama・chiba・kanagawa_yokohama・kanagawa_kawasaki・nagoya・sakai・kobe・hiroshima・kitakyushu・fukuoka・toyama・toyota・suita・amagasaki・hakodate・mito・utsunomiya・saitama_kawagoe・kashiwa・fukui・gifu・toyonaka・kurume・otsu・asahikawa・aomori・koshigaya・kanazawa・kofu・nara・tottori・matsue・kurashiki・fukuyama・shimonoseki の stats.town_population）では、町丁・字等の 2020 年の人口に、住民基本台帳の町丁の 2021 年1月1日からの増減を足します（estimation_method = 'town_registry'）。国勢調査と住民基本台帳では人数の数え方が違うので、増減には「2020 年の人口 ÷ 住民基本台帳の 2021 年1月1日の人口」を掛けます。人口が増えた町丁では、掛ける値の上限を 1 にします。人の少なかった町丁に大きな集合住宅ができたときに、国勢調査と住民基本台帳のわずかな差が、増えた人数の分だけ大きくなるのを防ぐためです。住民基本台帳の町丁には国勢調査のコードが無いので、区市町村ごとに名前を正規化して照合します。国勢調査が丁目をまとめて1つにしている町丁・字等には、住民基本台帳のその町の丁目の和を当てます。住居表示の実施で町の一部が新しい丁目になり、国勢調査に無い丁目の行（「南大谷1丁目」）ができたときは、名前から「N丁目」を除いた町（「南大谷」）に足します。途中の年に住民基本台帳の町の行が無くなり、丁目の行だけになる町では、どの年も町の行と丁目の行の和を当てます。国勢調査が住民基本台帳の町を小字や区に分けている町丁・字等には、その町の増減を当てます。札幌市が公開している 2021 年1月1日のファイルは 2021 年4月1日のファイルと中身が同じなので、札幌市の 2021 年1月1日には、2020 年 10 月1日と 2021 年4月1日の人口の平均を使います。住民基本台帳は各年の1月1日に最も近い時点を使います（東京都・札幌市・仙台市・さいたま市・名古屋市・豊田市・水戸市・川越市・福井市・豊中市・久留米市・旭川市・青森市・越谷市・金沢市は1月1日、千葉市・横浜市・川崎市・堺市・神戸市・広島市・富山市・吹田市・函館市・甲府市・鳥取市・松江市・倉敷市・下関市は 12 月末、北九州市・尼崎市・福山市は3月末、奈良市は4月1日、福岡市は 2023 年までは 12 月末、2024 年からは 9 月末、宇都宮市は 2022 年までは3月末、2023 年からは 12 月末、柏市は 2021 年は3月末、2022 年からは 12 月末、岐阜市は前年の 10 月1日、大津市は 2024 年までは3月末、2025 年からは前年の 9 月末）。1月1日とのずれのうち区の合計の動きは、次の倍率で市区町村の合計に合わせるときに消えます。その年に照合できない町丁・字等（町名が変わった町丁や、住民基本台帳の公開がその年まで無い地域）は、最後に照合できた年の値を、0〜3 の値の伸び（その年 ÷ 最後に照合できた年）で延ばします（estimation_method = 'town_registry_extended'）。一度も照合できなかった町丁・字等は 0〜3 の値のままにし（estimation_method = 'cohort'）、市区町村の合計が 0〜3 の合計と同じになるよう、市区町村ごとに同じ倍率で合わせます。男女・年齢の割合は 0〜3 のままです。この地域では、施設等の世帯の人も町丁・字等の人口と同じ倍率で動きます
5. 令和7年国勢調査の町丁・字等の人口を、令和2年の町丁・字等に移します。コードと名前が同じ町丁・字等、同じ市区町村で名前が同じもの、コードだけが同じもの、丁目などに分かれたもの（分かれた先の和）の順に対応させ、令和2年に無い丁目は、名前から「N丁目」を除いた町に足します。国勢調査の間で、同じコードが別の町丁を指すように変わった所があるので、名前も確かめます。対応の決まらない町丁・字等の人口は、市区町村の中で、0〜4 の 2025 年 10 月 1 日の値より人口が少ない町丁・字等に、足りない人数の比で配ります。足りない人数の合計を超えた分は、0〜4 の値の比で配ります。2025 年 10 月 1 日の値は、2025 年と 2026 年の1月1日の値を日数で内分します。市区町村の合計は令和7年国勢調査と一致します。移した人口は population_2025 の列にあります
6. 移した 2025 年の人口に、0〜4 の値の 2025 年 10 月 1 日からの増減を足します。増減には 4 と同じように「2025 年の人口 ÷ 0〜4 の 2025 年 10 月 1 日の値」を掛け、0〜4 の値が 2025 年 10 月 1 日より多い年は、掛ける値の上限を 1 にします。2025 年 10 月 1 日より後の年は、この値を使います
7. 2021〜2025 年の各年1月1日は、0〜4 の値と 6 の値を、2 つの国勢調査からの日数で加重平均します。2020 年 10 月 1 日に近いほど 0〜4 の値を、2025 年 10 月 1 日に近いほど 6 の値を重く見ます。市区町村の合計にも 6 と 7 を当て、町丁・字等の値を、市区町村ごとに同じ倍率でこの合計に合わせます。年齢区分の割合にも 6 と 7 を当てます

値は国勢調査の水準です。住民基本台帳の人数ではなく、増減だけを使っています。国勢調査と住民基本台帳では、住所を届けずに住む人や学生などの数え方が違うので、市区町村の合計は住民基本台帳の人口と一致しません。

精度: 0〜4 の手順で 2020 年の国勢調査から進めた 2025 年 10 月 1 日の人口を、令和7年国勢調査と比べました。令和7年国勢調査は 0〜4 の計算に使っていないので、国勢調査から約 5 年たったときの誤差にあたります。コードと名前が両年で同じで秘匿の無い 193,891 町丁・字等（1,876 市区町村）での結果です。WAPE は町丁ごとの誤差の絶対値の合計を、実際の人口の合計で割った値です。相関は 2020 年からの増減率の相関で、2020 年に 100 人以上の町丁・字等で測っています。

| 方法 | WAPE | 増減率の相関 | (b) より誤差の小さい市区町村 |
|---|---|---|---|
| この推計（0〜4） | 4.65% | 0.610 | 1,442 / 1,876 |
| 町丁別の住民基本台帳を使わない（0〜3 だけ） | 5.65% | 0.372 | 1,374 / 1,876 |
| (a) 2020 年のまま | 7.19% | なし | 218 / 1,876 |
| (b) 市区町村の増減率を全町丁に一律に掛ける | 5.92% | 0.311 | − |

町丁別の住民基本台帳の増減で決めた 39,925 町丁・字等に限ると、WAPE はこの推計が 2.53%、0〜3 だけが 5.41%、(a) が 5.91%、(b) が 5.55% です。平成27年国勢調査から同じように令和2年国勢調査の人口を推計したときの WAPE は 5.51% でした。

公表している値は、5〜7 で令和7年国勢調査にも合わせてあります。2021〜2025 年の1月1日の町丁・字等の人口には比べられる国勢調査が無いので、合わせた後の誤差は測っていません。2025 年 10 月 1 日から離れるほど誤差が大きくなります。

| 区分 | 人口の決め方 | 町丁・字等 | この推計の WAPE | 0〜3 だけの WAPE | (b) の WAPE | (b) より誤差の小さい市区町村 |
|---|---|---|---|---|---|---|
| 東京都の特別区 | 町丁別の住民基本台帳 | 3,013 | 1.94% | 4.52% | 4.49% | 23 / 23 |
| 東京都のその他の市町村 | 町丁別の住民基本台帳 | 2,239 | 2.38% | 4.79% | 4.96% | 35 / 39 |
| 札幌市の区 | 町丁別の住民基本台帳 | 5,246 | 3.12% | 7.31% | 7.27% | 10 / 10 |
| 仙台市の区 | 町丁別の住民基本台帳 | 935 | 2.71% | 6.27% | 6.10% | 5 / 5 |
| さいたま市の区 | 町丁別の住民基本台帳 | 651 | 2.05% | 5.03% | 5.44% | 10 / 10 |
| 千葉市の区 | 町丁別の住民基本台帳 | 498 | 2.23% | 6.40% | 6.68% | 6 / 6 |
| 横浜市の区 | 町丁別の住民基本台帳 | 1,623 | 1.87% | 4.08% | 4.24% | 18 / 18 |
| 川崎市の区 | 町丁別の住民基本台帳 | 638 | 1.80% | 4.18% | 4.08% | 7 / 7 |
| 名古屋市の区 | 町丁別の住民基本台帳 | 3,953 | 3.72% | 7.40% | 7.52% | 16 / 16 |
| 堺市の区 | 町丁別の住民基本台帳 | 887 | 2.23% | 5.41% | 5.45% | 7 / 7 |
| 神戸市の区 | 町丁別の住民基本台帳 | 2,591 | 3.50% | 6.37% | 6.20% | 9 / 9 |
| 広島市の区 | 町丁別の住民基本台帳 | 1,016 | 2.22% | 5.60% | 5.63% | 8 / 8 |
| 北九州市の区 | 町丁別の住民基本台帳 | 1,425 | 3.56% | 6.96% | 7.24% | 7 / 7 |
| 福岡市の区 | 町丁別の住民基本台帳 | 1,050 | 2.43% | 6.01% | 6.26% | 7 / 7 |
| 富山市 | 町丁別の住民基本台帳 | 1,349 | 4.28% | 7.40% | 7.82% | 1 / 1 |
| 豊田市 | 町丁別の住民基本台帳 | 909 | 4.80% | 7.85% | 7.83% | 1 / 1 |
| 吹田市 | 町丁別の住民基本台帳 | 185 | 1.91% | 7.44% | 7.84% | 1 / 1 |
| 尼崎市 | 町丁別の住民基本台帳 | 376 | 2.39% | 4.92% | 5.25% | 1 / 1 |
| 函館市 | 町丁別の住民基本台帳 | 193 | 2.26% | 4.17% | 4.69% | 1 / 1 |
| 水戸市 | 町丁別の住民基本台帳 | 232 | 2.51% | 6.00% | 6.42% | 1 / 1 |
| 宇都宮市 | 町丁別の住民基本台帳 | 492 | 3.01% | 5.39% | 5.71% | 1 / 1 |
| 川越市 | 町丁別の住民基本台帳 | 232 | 2.54% | 4.09% | 4.30% | 1 / 1 |
| 柏市 | 町丁別の住民基本台帳 | 290 | 2.60% | 6.15% | 6.82% | 1 / 1 |
| 福井市 | 町丁別の住民基本台帳 | 696 | 3.61% | 6.25% | 6.90% | 1 / 1 |
| 岐阜市 | 町丁別の住民基本台帳 | 1,880 | 5.08% | 8.71% | 9.42% | 1 / 1 |
| 豊中市 | 町丁別の住民基本台帳 | 320 | 2.50% | 5.21% | 5.35% | 1 / 1 |
| 久留米市 | 町丁別の住民基本台帳 | 271 | 2.62% | 4.90% | 5.02% | 1 / 1 |
| 大津市 | 町丁別の住民基本台帳 | 423 | 2.64% | 7.12% | 7.65% | 1 / 1 |
| 旭川市 | 町丁別の住民基本台帳 | 1,899 | 5.77% | 8.58% | 8.27% | 1 / 1 |
| 青森市 | 町丁別の住民基本台帳 | 470 | 3.08% | 4.99% | 5.05% | 1 / 1 |
| 越谷市 | 町丁別の住民基本台帳 | 194 | 1.85% | 3.04% | 3.63% | 1 / 1 |
| 金沢市 | 町丁別の住民基本台帳 | 785 | 3.31% | 5.46% | 5.99% | 1 / 1 |
| 甲府市 | 町丁別の住民基本台帳 | 208 | 2.70% | 4.94% | 5.46% | 1 / 1 |
| 奈良市 | 町丁別の住民基本台帳 | 609 | 3.67% | 6.34% | 6.57% | 1 / 1 |
| 鳥取市 | 町丁別の住民基本台帳 | 608 | 3.51% | 6.06% | 6.80% | 1 / 1 |
| 松江市 | 町丁別の住民基本台帳 | 248 | 2.61% | 5.83% | 6.16% | 1 / 1 |
| 倉敷市 | 町丁別の住民基本台帳 | 525 | 3.09% | 5.53% | 6.20% | 1 / 1 |
| 福山市 | 町丁別の住民基本台帳 | 442 | 3.98% | 6.17% | 6.32% | 1 / 1 |
| 下関市 | 町丁別の住民基本台帳 | 688 | 3.81% | 7.46% | 7.97% | 1 / 1 |
| その他の政令指定都市の区 | 0〜3 | 10,967 | 6.19% | 6.19% | 6.37% | 40 / 58 |
| 埼玉・千葉・神奈川・愛知・京都・大阪・兵庫・奈良のその他の市区町村 | 0〜3 | 35,564 | 5.42% | 5.42% | 5.67% | 246 / 335 |
| その他の道県の市区町村 | 0〜3 | 107,071 | 5.91% | 5.91% | 6.35% | 963 / 1,286 |

推計の限界:
- 令和2年と令和7年の国勢調査の間に境界・名前・コードが変わった町丁・字等では、5 の対応が実際の境界とずれることがあります。コードと名前が同じでも境界が変わった町丁・字等では、境界の変更で動いた人口も増減に入ります。新しい町の名前が元の町の名前と違うときは、元の町丁・字等の人口が実際より少なくなることがあります
- 2021〜2025 年1月1日の値は、2 つの国勢調査の間を住民基本台帳の増減で埋めた値です。町丁別の住民基本台帳を使わない地域では、増減のあった年が実際とずれます
- 町丁別の住民基本台帳を使う地域では、名前を一度も照合できない町丁・字等は 0〜3 の値のままです。途中の年から照合できなくなった町丁・字等（町名の変更・住居表示の実施で名前が変わった町丁など）は、最後に照合できた年の値を延ばします。2026 年の値を 1〜3 年前の値から延ばして、2026 年の町丁の住民基本台帳で決めた値と比べると、WAPE は 1 年で 1.54%、2 年で 2.55%、3 年で 3.31% でした（0〜3 の値は 4.75%）。2021〜2026 年に照合できた人口は、東京都で 99.4〜99.7%、札幌市で 99.9%、仙台市で 98.5%、さいたま市で 99.9% 超、千葉市で 100%、横浜市で 99.8%、川崎市で 98.5〜99.2%、名古屋市で 99.2〜99.7%、堺市で 99.8%、神戸市で 98.8%、広島市で 99.8〜99.9%、北九州市で 99.9〜100%、福岡市で 97.9〜99.4%、富山市で 96.2%、豊田市で 98.7%、吹田市と尼崎市で 99.9% 超、函館市・水戸市・柏市・福井市で 100%、宇都宮市で 99.0%、川越市で 99.9% 超、岐阜市で 99.3%、豊中市で 96.6%、久留米市で 99.9% 超、大津市で 98.1%、旭川市で 99.0%、青森市で 98.5%、越谷市・甲府市・倉敷市で 100%、金沢市・福山市・下関市で 99.6%、奈良市で 99.9%、鳥取市で 99.7%、松江市で 99.9% 超です（途中の年から照合できなくなり、値を延ばした町丁・字等を含みます）。大津市の 2021 年までの住民基本台帳には小さい町丁を近隣と合算した行があり、その町丁は照合できません。福岡市の住民基本台帳は日本人だけの人口ですが、使うのは増減だけです。町丁の年齢別の人口は住民基本台帳に無いので、男女・年齢の割合は 0〜3 のままです
- 町丁別の住民基本台帳を使わない地域では、町丁の中の人の動き（転入・転出・死亡）は、市区町村の同じ年齢の人と同じだと仮定します。新しい住宅地やマンションの開発、施設の開所・閉所は、2025 年 10 月までの分は令和7年国勢調査の人口に入り、その後の分は入りません
- 施設等の世帯の人の年齢の内訳は小地域集計に無いので、町丁の男女・年齢の割合と同じだと仮定します
- 町丁の 2020 年の人口と年齢の割合、秘匿の町丁・字等、福島県の浜通りの 13 市町村の扱いは future_population.population_by_small_area と同じです
- 住民基本台帳にその年か 2021 年の行が無い市区町村（2024 年に区を再編した浜松市の区など）は、名前がその前に付く市の率を使い、それも無ければ都道府県の率を使います
- 住民基本台帳の年齢別の人口には、外国人住民の内訳が非公表の市区町村の外国人と、年齢不詳の人が入っていません

市区町村の合計は、令和2年と令和7年の国勢調査の人口の間を、住民基本台帳の増減で埋めた値です。
