# 建物の区分別 世帯の型の割合（推計）

町丁・字等（国勢調査の小地域）と建物の区分（building_group）ごとに、そこに住む世帯の型の割合を推計したテーブルです。buildings.population_by_building と key_code・building_group で結合し、households_exact に share を掛けると、建物ごとの世帯の型別の世帯数になります。

世帯の型（variable）は次の 5 つで、それぞれ category の share を足すと 1 になります。
- household_size: 世帯人員（1・2・3・4・5・6_over）
- family_type: 家族類型（couple_only 夫婦のみ、couple_and_children 夫婦と子供、single_parent ひとり親と子供、other_relatives 核家族以外の親族のみ、non_relatives_and_one_person 非親族を含む世帯と単独世帯）
- with_under_6・with_under_18・with_65_over: 6 歳未満・18 歳未満・65 歳以上の世帯員のいる世帯（yes）といない世帯（no）

区分は buildings.population_share_by_age と同じ 6 つです。町丁・字等の世帯人員別・家族類型別の一般世帯数（令和2年・令和7年国勢調査、year ごと）を、町丁・字等の区分ごとの世帯数（buildings.population_by_building の合計）に分けます。区分ごとの構成の目安（全国で 1 つ）から始め、町丁・字等ごとに、世帯の型ごとの数と区分ごとの世帯数の両方に合うように交互に合わせます（反復比例調整、4 回）。全国の目安を合わせた結果から作り直し、これを 3 回繰り返します。世帯の型ごとに別々に分けるので、型どうしの組み合わせ（例: 65 歳以上の世帯員のいる 1 人世帯）は持っていません。内訳が無い町丁・字等は市区町村の割合を使います。

推計の限界:
- 同じ町丁・字等の同じ区分の建物は、どれも同じ割合です
- 建物の世帯数は主世帯、割合のもとは一般世帯（間借りなどを含む）の内訳です
- 精度は buildings.population_by_building の説明にあります
