# 建物の区分別 男女・年齢 5 歳階級の人口の割合（推計）

町丁・字等（国勢調査の小地域）と建物の区分（building_group）ごとに、そこに住む人の男女・年齢 5 歳階級（0〜4 歳から 70〜74 歳、75 歳以上）の割合を推計したテーブルです。buildings.population_by_building と key_code・building_group で結合し、population_exact に share を掛けると、建物ごとの男女・5 歳階級別人口になります。

区分は、一戸建を建築年で 3 つ（2005 年以降・1980 年以前・それ以外と建築年不明）、共同住宅を 2 つ（1〜2 階・3 階以上）、それ以外の建物を 1 つにした 6 つです。町丁・字等の男女・5 歳階級別人口（令和2年国勢調査）を、町丁・字等の区分ごとの人口（buildings.population_by_building の合計）に分けます。区分ごとの年齢の構成の目安（全国で 1 つ）から始め、町丁・字等ごとに、男女・年齢別の人口と区分ごとの人口の両方に合うように交互に合わせます（反復比例調整、4 回）。全国の目安を合わせた結果から作り直し、これを 3 回繰り返します。

町丁・字等の区分の人口に share を掛けて足すと、国勢調査の男女・5 歳階級別人口の割合（年齢不詳を除く）で町丁・字等の人口を分けた値に一致します。年齢の内訳が無い町丁・字等は市区町村の割合を使います。

推計の限界:
- 同じ町丁・字等の同じ区分の建物は、どれも同じ割合です
- 75 歳以上は国勢調査の町丁・字等の表が 1 つの階級なので分けられません
- 250m メッシュの公表値は 15 歳未満・15〜64 歳・65 歳以上・75 歳以上と男女しか無いので、5 歳ごとの精度は測れていません。測った精度は buildings.population_by_building の説明にあります

## English

Estimated shares of the population by sex and 5-year age group (0-4 to 70-74, and 75 and over) for each town and block area (small area of the Population Census) and building group (building_group). Join with buildings.population_by_building on key_code and building_group, and multiply population_exact by share to get the population by sex and 5-year age group of each building.

There are six groups: detached houses by year of construction (2005 or later, 1980 or earlier, other or unknown), apartments (1-2 storeys, 3 or more storeys), and other buildings. The population by sex and 5-year age group of each area (2020 Population Census) is divided among the population of each group in the area (the sum of buildings.population_by_building). Starting from a national age profile for each group, each area is fitted alternately to its population by sex and age and to the population of each group (iterative proportional fitting, four rounds). The national profiles are then rebuilt from the fitted result, three times.

Multiplying the population of each group by share and summing over the area gives the area population divided by the census shares by sex and 5-year age group (excluding unknown age). Areas without an age breakdown use the shares of the municipality.

Limits of the estimate:
- Buildings of the same group in the same area have the same shares
- 75 and over cannot be divided because the census small area table has a single class for it
- Published 250 m mesh values exist only for under 15, 15-64, 65 and over, 75 and over and by sex, so accuracy by 5-year group is not measured. The measured accuracy is in the description of buildings.population_by_building
