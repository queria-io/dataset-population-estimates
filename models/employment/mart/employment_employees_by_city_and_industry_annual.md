# 市区町村・産業大分類別 毎年の従業者数（推計）

民営事業所の従業者数を、市区町村と産業大分類ごとに、2012〜2024 年の毎年 6 月 1 日について持つテーブルです。1 行が 1 つの市区町村 × 産業大分類 × 年です。

作り方: 5 回の経済センサス（2012 年 2 月 1 日、2014 年 7 月 1 日、2016 年 6 月 1 日、2021 年 6 月 1 日、2024 年 6 月 1 日）の値を、市区町村と産業大分類ごとに直線でつなぎ、毎年 6 月 1 日の値を日数で求めます。ほかの統計で補正していません。2012〜2021 年の調査は社会・人口統計体系、2024 年は令和6年経済センサス‐基礎調査の参考表の値です。

使い方と限界:
- 前後の調査の間はまっすぐ動いたとみなします。2020 年の宿泊業・飲食サービス業のように、間の年だけに起きた増減は出ません
- 調査の範囲と名簿の作り方は回ごとに違います。基礎調査（2014 年・2024 年）と活動調査（2012 年・2016 年・2021 年）の間の増減には、その違いが混ざります
- 2024 年の参考表は、2024 年の調査が対象にしていない、雇用者のいない個人経営の事業所に 2021 年の調査の値を使って作られています
- 値が無い所は 0 とみなします。東日本大震災の後に調査をしなかった福島県の町村（大熊町・双葉町など）では、2012 年や 2014 年の値が 0 になり、その後の調査までの年も実際と合いません
- 2024 年より後の年はありません
- 国・地方公共団体の事業所と、農業・林業・漁業の個人経営は含みません

精度: 間の調査を 1 つ隠し、その前後の調査から同じ方法で推計して、隠した調査の値と比べた差（WAPE、市区町村 × 産業大分類）です。「全国の伸び」は、前の調査の値に、隠した年までの産業別の全国の伸び（実際の値）を一律に掛けた場合です。

| 隠した年 | 使った調査 | 前の調査のまま | 全国の伸び | この表の方法 |
| --- | --- | --- | --- | --- |
| 2014 | 2012・2016 | 8.21% | 6.81% | 5.15% |
| 2016 | 2012・2021 | 9.91% | 8.04% | 6.36% |
| 2016 | 2014・2021 | 5.87% | 5.47% | 4.86% |
| 2021 | 2016・2024 | 9.80% | 7.01% | 5.63% |

この表では前後の調査の間隔が 2〜5 年で、上の比較（4〜9 年）より短くなります。

出典: 総務省・経済産業省「経済センサス‐活動調査」（平成24年・平成28年・令和3年）、総務省「経済センサス‐基礎調査」（平成26年・令和6年）、総務省統計局「社会・人口統計体系」を Queria が加工して作成。

## English

Number of employees of private establishments by municipality and major industry group, as of June 1 of each year from 2012 to 2024. Each row is one municipality × major industry group × year.

Method: the values of five Economic Censuses (February 1, 2012; July 1, 2014; June 1, 2016; June 1, 2021; June 1, 2024) are connected with straight lines for each municipality and industry, and the value on June 1 of each year is computed by the number of days. No other statistics are used for adjustment. Values for 2012 to 2021 come from the System of Social and Demographic Statistics, and values for 2024 come from the reference tables of the 2024 Economic Census for Business Frame.

Use and limits:
- Values are assumed to move in a straight line between censuses. Changes that happened only between censuses, such as accommodations and food services in 2020, do not appear
- The coverage and the business register differ by census. Changes between the frame censuses (2014, 2024) and the business activity censuses (2012, 2016, 2021) include those differences
- The 2024 reference tables use 2021 census values for sole proprietorships without employees, which the 2024 census did not cover
- Missing values are treated as 0. In towns and villages of Fukushima that were not surveyed after the Great East Japan Earthquake (such as Okuma and Futaba), the 2012 or 2014 value is 0, and the years until the next census do not match reality either
- There are no years after 2024
- National and local government establishments, and sole proprietorships in agriculture, forestry and fisheries, are not included

Accuracy: one census in the middle was hidden and estimated with the same method from the censuses before and after it (WAPE, municipality × major industry group). "National growth" multiplies the previous census by the actual national growth of each industry up to the hidden year.

| Hidden year | Censuses used | No change | National growth | This table |
| --- | --- | --- | --- | --- |
| 2014 | 2012, 2016 | 8.21% | 6.81% | 5.15% |
| 2016 | 2012, 2021 | 9.91% | 8.04% | 6.36% |
| 2016 | 2014, 2021 | 5.87% | 5.47% | 4.86% |
| 2021 | 2016, 2024 | 9.80% | 7.01% | 5.63% |

In this table the censuses before and after are 2 to 5 years apart, shorter than in the comparison above (4 to 9 years).

Source: Processed by Queria from "Economic Census for Business Activity" (2012, 2016, 2021; Ministry of Internal Affairs and Communications and Ministry of Economy, Trade and Industry), "Economic Census for Business Frame" (2014, 2024; Ministry of Internal Affairs and Communications), and "System of Social and Demographic Statistics" (Statistics Bureau).
