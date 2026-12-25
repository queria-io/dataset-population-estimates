# 250m メッシュ別の各年1月1日の人口（推計）

250m メッシュごとの、2021 年から住民基本台帳の最新の年までの各年1月1日の人口と年齢区分別の人口の推計です。1 行が 1 つの 250m メッシュと 1 つの年です。

町丁・字等別の各年の推計（current_population.population_by_small_area）を、建物ごとの推計人口（buildings.population_by_building、2020 年）の割合でメッシュに配ります。

1. 町丁・字等 × メッシュごとに、代表点がメッシュに入る建物の推計人口を、15 歳未満・15〜64 歳・65 歳以上・75 歳以上に分けて足し、町丁・字等の合計に対する割合を出します。ある年齢の人が建物の推計に 1 人もいない町丁・字等では、総数の割合を使います
2. 町丁・字等のその年の年齢別の人口に 1 の割合を掛け、メッシュごとに足します。総数は年齢 3 区分の合計です
3. 推計人口のある建物が無い町丁・字等（104 か所、約 2.3 万人）は、町丁・字等の中の 1 点のメッシュに全員を置きます

全国の合計は、小数第1位に丸める差を除いて、町丁・字等別の推計の合計と一致します。

推計の限界:
- 町丁の中の人の分布は 2020 年のまま変わらないとみなします。同じ町丁の中で新しい住宅が建った場所の増加は町丁の全体に配られるので、開発のあった町丁では、メッシュの値が実際と大きくずれることがあります
- 町丁・字等別の推計と、建物ごとの推計の誤差を引き継ぎます。それぞれの精度は、2 つの表のガイドにあります
- 令和2年国勢調査より後の年は、比べられる 250m メッシュの公表値が無いので、メッシュの増減の精度は確かめていません。2021 年の値と令和2年国勢調査（2020 年 10 月 1 日）の 250m メッシュの人口の差の絶対値の合計は、国勢調査の人口の合計の 1.3% です。建物ごとの推計は国勢調査のメッシュの人口に合わせてあるので、この値は精度ではなく、起点の水準がそろっていることを示します
- 値は国勢調査の水準で、住民基本台帳の人数ではありません

## English

Estimates of the population and the population by age group of each 250 m mesh on January 1 of each year, from 2021 to the latest year of the Basic Resident Register. Each row is one 250 m mesh in one year.

The estimates by town and block area for each year (current_population.population_by_small_area) are distributed to meshes by the share of the estimated population of buildings (buildings.population_by_building, 2020).

1. For each pair of area and mesh, the estimated population of the buildings whose representative point is in the mesh is summed for ages under 15, 15 to 64, 65 and over, and 75 and over, and divided by the total of the area. Where the building estimates have nobody of an age group in an area, the share of the total population is used
2. The population of the area by age group in the year is multiplied by the shares of step 1 and summed by mesh. The total is the sum of the three age groups
3. For areas with no building that has an estimated population (104 areas, about 23,000 people), everyone is placed in the mesh of one point inside the area

The national total matches the total of the estimates by town and block area, apart from rounding to one decimal place.

Limits of the estimate:
- The distribution of people within an area is assumed to stay as it was in 2020. Growth from new housing in one part of an area is spread over the whole area, so mesh values can be far off in areas with development
- The errors of the estimates by town and block area and of the building estimates carry over. Their accuracy is in the guides for those two tables
- There are no published 250 m mesh values to compare with for years after the 2020 Population Census, so the accuracy of the change by mesh has not been checked. The sum of absolute differences between the 2021 values and the 250 m mesh population of the 2020 Population Census (October 1, 2020) is 1.3% of the census population. The building estimates are fitted to the census mesh population, so this shows that the starting level agrees, not the accuracy
- Values are at the census level. They are not Basic Resident Register counts
