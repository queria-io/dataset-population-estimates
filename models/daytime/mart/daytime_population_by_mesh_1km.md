# 1kmメッシュ別 昼間人口（推計）

1km メッシュ（3 次メッシュ）別の昼間人口・夜間人口・昼夜間人口比率です。昼間人口は推計値です。

昼間人口は、市区町村より細かい単位では公表されていません。そこで、市区町村の公表値（令和2年国勢調査、社会・人口統計体系 A6101〜A6106）を「その場に残る人」と「そこで従業・通学する人」に分け、前者はメッシュの夜間人口の割合で、後者はメッシュの従業者数（平成28年経済センサス）の割合で、メッシュに配分します。配分は市区町村の中で正規化するので、市区町村ごとに合計すると公表昼間人口（A6107）に一致します。

市区町村をまたぐメッシュは、中心点がある市区町村に全体を割り当てます。

推計の限界:
- 従業者数は平成28年の経済センサスで、A～R の全産業（S 公務を除く）です。官公庁が集まる所は小さく出ます
- 通学による流入は、学校所在地別の在学者数が公的オープンデータに無いため、従業者数の分布で代用します
- 買い物客・観光客は含みません（公表昼間人口も同じです）

mesh_code は、e_stat の境界データ boundary.mesh_1km_boundaries と同じ体系です。

## English

The daytime population, nighttime population, and daytime-to-nighttime population ratio of each 1 km mesh (third-order mesh). The daytime population is an estimate.

The daytime population is not published for units smaller than a municipality. This table splits the published value of each municipality (2020 Population Census, System of Social and Demographic Statistics A6101 to A6106) into "people who stay in the place" and "people who work or attend school there", and allocates them to meshes: the former in proportion to the nighttime population of the mesh, and the latter in proportion to the number of employees of the mesh (2016 Economic Census for Business Activity). The allocation is normalized within each municipality, so the total for each municipality matches the published daytime population (A6107).

A mesh that straddles municipalities is assigned entirely to the municipality that contains its center point.

Limits of the estimate:
- The number of employees is from the 2016 Economic Census and covers all industries A to R (excluding S, public administration). Areas where government offices are concentrated come out small
- Inflow for school attendance is approximated by the distribution of employees, because public open data has no number of students by school location
- Shoppers and tourists are not included (the published daytime population does not include them either)

mesh_code uses the same system as mesh_1km_boundaries in the e_stat boundary data.
