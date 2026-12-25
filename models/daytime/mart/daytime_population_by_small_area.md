# 町丁・字等別 昼間人口（推計）

町丁・字等（国勢調査の小地域）別の昼間人口・夜間人口・昼夜間人口比率です。昼間人口と従業者数は推計値です。

市区町村の公表昼間人口（令和2年国勢調査、社会・人口統計体系 A6101〜A6106）を「その場に残る人」と「そこで従業・通学する人」に分け、前者は町丁・字等の夜間人口の割合で、後者は町丁・字等の従業者数の割合で配分します。町丁・字等の従業者数は公表されていないので、1km メッシュの従業者数（平成28年経済センサス）を、メッシュと町丁・字等が重なる面積の割合で配分して作ります。配分は市区町村の中で正規化するので、市区町村ごとに合計すると公表昼間人口（A6107）に一致します。

推計の限界:
- 従業者数はメッシュの中で一様に分布していると仮定します。工場・大学・病院のように一か所に集まる所は、周りの町丁・字等に平均されます
- 官公庁が集まる所は小さく出ます（従業者数に S 公務が入らないためです）
- 通学による流入は、従業者数の分布で代用します
- 買い物客・観光客は含みません（公表昼間人口も同じです）

key_code は、e_stat の境界データ small_area_boundaries・国勢調査の小地域集計の key_code と同じ体系です。9 桁（字）と 11 桁（丁目）の両方を持ち、1 つの地点はどちらか一方にだけ入ります。

## English

The daytime population, nighttime population, and daytime-to-nighttime population ratio of each town and block area (small area of the national census). The daytime population and the number of employees are estimates.

The published daytime population of each municipality (2020 Population Census, System of Social and Demographic Statistics A6101 to A6106) is split into "people who stay in the place" and "people who work or attend school there". The former is allocated in proportion to the nighttime population of each town and block area, and the latter in proportion to its number of employees. The number of employees per town and block area is not published, so it is built by allocating the number of employees of each 1 km mesh (2016 Economic Census for Business Activity) in proportion to the area where the mesh and the town and block area overlap. The allocation is normalized within each municipality, so the total for each municipality matches the published daytime population (A6107).

Limits of the estimate:
- Employees are assumed to be spread uniformly within a mesh. Places where employees are concentrated in one spot, such as factories, universities, and hospitals, are averaged into the surrounding areas
- Areas where government offices are concentrated come out small (the number of employees does not include S, public administration)
- Inflow for school attendance is approximated by the distribution of employees
- Shoppers and tourists are not included (the published daytime population does not include them either)

key_code uses the same system as key_code in the e_stat boundary data small_area_boundaries and in the census small area tabulations. It has both 9-digit codes (aza) and 11-digit codes (chome), and each location appears under only one of them.
