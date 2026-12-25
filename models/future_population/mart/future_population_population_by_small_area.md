# 町丁・字等別の将来推計人口（推計）

町丁・字等ごとの、2025〜2050 年（5 年ごと）の人口と年齢区分別の人口の推計です。1 行が 1 つの町丁・字等と 1 つの年です。

町丁・字等の 2020 年の男女・5 歳階級別の人口（令和2年国勢調査）を、同じ市区町村の同じ生まれ年の人と同じ率で 5 年ずつ進めます。率は、国立社会保障・人口問題研究所の日本の地域別将来推計人口（令和5年推計、ipss.regional_projection.population_by_city）から取ります。

  人口(町丁, 年, 階級) = 人口(町丁, 2020, 5年×k 若い階級) × 推計(市区町村, 年, 階級) ÷ 推計(市区町村, 2020, 5年×k 若い階級)

2020 年より後に生まれた世代は、市区町村の推計を町丁の 20〜39 歳の女性の人口に比例して配分します。2020 年に市区町村でその世代が 0 人のとき（小さな村で転入を見込む世代など）は、町丁の人口の割合で配分します。この計算では、高齢者の多い町丁は人口が早く減り、子育て世代の多い町丁は子どもが増えます。市区町村ごとに合計すると、元の将来推計人口に一致します。

精度: 推計に使っていない公表値と比べました。WAPE は誤差の絶対値の合計を、実際の人口の合計で割った値です。

市区町村の合計は、令和7年国勢調査の人口と比べました。10 年先は、社人研の平成30年推計の 2025 年の値で測りました。「据え置き」は起点の年の人口のままにした場合です。輪島市と珠洲市は、令和6年能登半島地震より前に公表された推計を使っているので、2025 年の推計が実際より 20% と 33% 多くなっています。

| 市区町村の総人口 | 市区町村 | 推計の WAPE | 据え置きの WAPE | 誤差が 5% 以内の市区町村 |
|---|---|---|---|---|
| 5 年先（2020 → 2025 年） | 1,878 | 1.23% | 3.77% | 95.2% |
| 10 年先（2015 → 2025 年） | 1,791 | 2.70% | 6.90% | 80.9% |

町丁・字等は、同じ手法で平成27年国勢調査から 2020 年を推計し、令和2年国勢調査と比べました。市区町村の総人口は社人研の平成30年推計に合わせました。両年でコードが同じで秘匿・合算の無い 190,264 町丁・字等（1,786 市区町村、福島県を除く）での結果です。「一律」は、市区町村の増減率を全町丁に同じだけ掛けた場合です。

| 町丁・字等、5 年先（2015 → 2020 年） | 推計の WAPE | 一律の WAPE | 据え置きの WAPE |
|---|---|---|---|
| 総人口 | 6.40% | 6.70% | 7.50% |
| 起点の人口が 100 人未満 | 16.60% | 17.22% | 19.63% |
| 100 人以上 300 人未満 | 9.76% | 10.17% | 12.12% |
| 300 人以上 1,000 人未満 | 7.10% | 7.41% | 8.41% |
| 1,000 人以上 3,000 人未満 | 5.65% | 5.90% | 6.43% |
| 3,000 人以上 | 4.86% | 5.15% | 5.59% |
| 15 歳未満の人口 | 16.43% | 18.32% | 19.20% |
| 15〜64 歳の人口 | 7.88% | 9.23% | 10.31% |
| 65 歳以上の人口 | 6.35% | 10.88% | 9.86% |
| 75 歳以上の人口 | 9.01% | 17.87% | 17.29% |

市区町村の合計と、町丁の年齢構成の変化はよく合います。町丁の総人口の増減はあまり当たらず、増減率の相関は 0.28 です（2015 年に 100 人以上の町丁・字等）。300 人未満の町丁・字等の値は、単独で使わず、周りの町丁・字等と合計して使ってください。生まれ年ごとに進める率は、平成30年推計の年齢別の値の代わりに国勢調査の実際の値から作りました（総人口は市区町村の率、年齢別は全国の率）。総人口は全国の率で作っても 6.39% です。

町丁・字等の 10 年先（2015 → 2025 年）は、町丁別の住民基本台帳の増減から推計した人口（current_population.population_by_small_area）と比べ、31,393 町丁・字等で WAPE 9.43%（一律 9.64%、据え置き 10.21%）でした。2030 年以降の値は、比べる公表値がまだありません。

推計の限界:
- 町丁の中の人の動き（転入・転出・死亡）は、市区町村の同じ年齢の人と同じだと仮定します。新しい住宅地の開発や、施設の開所・閉所は入りません
- 町丁の 2020 年の人口は、境界データの人口です。男女・年齢の割合は国勢調査の小地域集計から取り、市区町村の合計が推計の 2020 年の男女・年齢別の人口に合うように、市区町村の中で男女・年齢ごとに同じ倍率で補正します（推計は年齢「不詳」を年齢ごとに割り振っているためです）。75 歳以上は 1 つの階級として進めます
- 国勢調査の年齢の内訳が無い町丁・字等は、市区町村の割合を使います
- 政令指定都市は区ごとに進めます
- 国勢調査で秘匿の町丁・字等は 2020 年の人口が 0 なので、将来も 0 になります。その人口は合算先の町丁・字等に入ります
- 福島県の浜通りの 13 市町村（いわき市・相馬市・南相馬市・広野町・楢葉町・富岡町・川内村・大熊町・双葉町・浪江町・葛尾村・新地町・飯舘村）は、元の将来推計人口が 13 市町村をまとめて推計しているので、13 市町村とも同じ率を使います

## English

Estimates of the population and the population by age group of each town and block area, for 2025 to 2050 at 5-year intervals. Each row is one town and block area in one year.

The 2020 population of each town and block area by sex and 5-year age group (2020 Population Census) is advanced 5 years at a time at the same rate as people of the same birth cohort in the same municipality. The rates come from the Regional Population Projections for Japan (2023 projections) of the National Institute of Population and Social Security Research (ipss.regional_projection.population_by_city).

  population(town, year, group) = population(town, 2020, group 5 years x k younger) x projection(municipality, year, group) / projection(municipality, 2020, group 5 years x k younger)

For cohorts born after 2020, the municipality projection is distributed in proportion to the number of women aged 20 to 39 in the town. When the municipality had no one in that cohort in 2020 (for example, cohorts expected to move into a small village), it is distributed in proportion to the population of the town. With this calculation, towns with many older residents shrink faster, and towns with many child-rearing households gain children. The total for each municipality matches the original population projection.

Accuracy: the estimates were compared with published figures that are not used in the estimate. WAPE is the sum of the absolute errors divided by the sum of the actual population.

Municipality totals were compared with the 2025 Population Census. The 10-year result uses the 2025 values of the institute's 2018 projections. "Unchanged" keeps the population of the starting year. For Wajima and Suzu, the projection was published before the 2024 Noto Peninsula earthquake, so the 2025 estimates are 20% and 33% above the actual population.

| Total population of municipalities | Municipalities | WAPE of the estimate | WAPE of unchanged | Municipalities within 5% |
|---|---|---|---|---|
| 5 years ahead (2020 to 2025) | 1,878 | 1.23% | 3.77% | 95.2% |
| 10 years ahead (2015 to 2025) | 1,791 | 2.70% | 6.90% | 80.9% |

For town and block areas, 2020 was estimated from the 2015 Population Census with the same method and compared with the 2020 Population Census. The total of each municipality was set to the institute's 2018 projections. The results cover the 190,264 areas (1,786 municipalities, excluding Fukushima Prefecture) whose code is the same in both years and whose figures are not suppressed or merged. "Uniform" applies the municipality's rate of change to all its areas.

| Town and block areas, 5 years ahead (2015 to 2020) | WAPE of the estimate | WAPE of uniform | WAPE of unchanged |
|---|---|---|---|
| Total population | 6.40% | 6.70% | 7.50% |
| Fewer than 100 people at the start | 16.60% | 17.22% | 19.63% |
| 100 to 299 people | 9.76% | 10.17% | 12.12% |
| 300 to 999 people | 7.10% | 7.41% | 8.41% |
| 1,000 to 2,999 people | 5.65% | 5.90% | 6.43% |
| 3,000 people or more | 4.86% | 5.15% | 5.59% |
| Population under 15 | 16.43% | 18.32% | 19.20% |
| Population aged 15 to 64 | 7.88% | 9.23% | 10.31% |
| Population aged 65 and over | 6.35% | 10.88% | 9.86% |
| Population aged 75 and over | 9.01% | 17.87% | 17.29% |

Municipality totals and changes in the age structure of towns match well. Changes in the total population of a town are not predicted well: the correlation of the rate of change is 0.28 (areas with 100 or more people in 2015). Do not use the value of an area with fewer than 300 people on its own; add it to the surrounding areas. In this test, the cohort rates were taken from the actual census figures (municipality rates for the total population, national rates for the age groups) in place of the age-specific values of the 2018 projections. With national rates, the total population result is 6.39%.

For 10 years ahead (2015 to 2025), town and block areas were compared with the population estimated from the change in the town-level Basic Resident Register (current_population.population_by_small_area). WAPE was 9.43% over 31,393 areas (uniform 9.64%, unchanged 10.21%). There are no published figures yet to compare with the values for 2030 and later.

Limits of the estimate:
- Movement of people within a town (moving in, moving out, deaths) is assumed to be the same as for people of the same age in the municipality. Development of new residential areas and the opening or closing of facilities are not included
- The 2020 population of a town is the population in the boundary data. The shares by sex and age come from the census small area tabulations, and are adjusted by the same factor for each sex and age within a municipality so that the municipality total matches the projected 2020 population by sex and age (the projection allocates "age unknown" to each age). People aged 75 and over are advanced as one group
- For a town and block area with no age breakdown in the census, the shares of the municipality are used
- Designated cities are projected ward by ward
- A town and block area whose census figures are suppressed has a population of 0 in 2020, so it stays 0 in the future. Its population is included in the town and block area it was merged into
- For the 13 municipalities of the Hamadori area of Fukushima Prefecture (Iwaki, Soma, Minamisoma, Hirono, Naraha, Tomioka, Kawauchi, Okuma, Futaba, Namie, Katsurao, Shinchi, and Iitate), the original population projection covers the 13 municipalities together, so the same rate is used for all of them
