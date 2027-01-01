---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: employment.employees_by_city_and_industry_annual
title:
  ja: 市区町村・産業大分類別 毎年の従業者数（推計）
  en: Estimated annual number of employees by municipality and industry
description:
  ja: '民営事業所の従業者数を、市区町村と産業大分類ごとに、2012〜2024 年の毎年 6 月 1 日について持つテーブルです。経済センサスの無い年は、前後の経済センサスの値を直線でつないだ推計です。


    - 1 行が 1 つの市区町村 × 産業大分類 × 年です。産業の計の行は無いので、合計は足して求めます

    - 政令指定都市は市、東京都は特別区ごとの行です。市区町村は 2024 年の調査のもので、過去の合併は合わせてあります

    - is_census が true の年（2016・2021・2024）は調査の値です

    - 間の年だけに起きた増減（2020 年の宿泊業・飲食サービス業など）は出ません


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。


    出典: 総務省・経済産業省「経済センサス‐活動調査」（平成24年・平成28年・令和3年）、総務省「経済センサス‐基礎調査」（平成26年・令和6年）、総務省統計局「社会・人口統計体系」を
    Queria が加工して作成。'
  en: 'Number of employees of private establishments by municipality and major industry
    group, as of June 1 of each year from 2012 to 2024. Years without an Economic
    Census are estimates that connect the censuses before and after with a straight
    line.


    - Each row is one municipality × major industry group × year. There are no rows
    for the total of industries, so sum them

    - Designated cities have one row for the city, and Tokyo has rows for the special
    wards. Municipalities are those of the 2024 census, and past mergers are aligned

    - Years with is_census = true (2016, 2021, 2024) are census values

    - Changes that happened only between censuses, such as accommodations and food
    services in 2020, do not appear


    The full method, accuracy and limits are in the guide for this table.


    Source: Processed by Queria from "Economic Census for Business Activity" (2012,
    2016, 2021; Ministry of Internal Affairs and Communications and Ministry of Economy,
    Trade and Industry), "Economic Census for Business Frame" (2014, 2024; Ministry
    of Internal Affairs and Communications), and "System of Social and Demographic
    Statistics" (Statistics Bureau).'
primary_key:
- city_code
- industry_code
- year
topics:
- 従業者数
- 経済センサス
- 産業
- 雇用
- 推計
temporal_coverage:
  start: '2012'
  end: '2024'
columns:
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
  description:
    ja: 政令指定都市は市、東京都は特別区
    en: Cities for designated cities, special wards for Tokyo
  entity: jp.city
- name: prefecture
  title: 都道府県名
- name: city_and_county
  title: 市区町村名
  description: 町村は郡を含む
- name: year
  title: 年
  description: 毎年 6 月 1 日現在
- name: industry_code
  title:
    ja: 産業大分類コード
    en: Industry code
  description: 日本標準産業分類の大分類（C〜R）。農業・林業・漁業は AB にまとめる
  dimension: categorical
- name: industry_name
  title:
    ja: 産業大分類
    en: Industry
- name: employees
  title:
    ja: 従業者数（推計）
    en: Employees (estimate)
  description: 民営事業所の従業者数。個人業主と無給の家族従業者を含む
- name: is_census
  title:
    ja: 調査の年か
    en: Whether the year is a census year
  description: true は経済センサスの調査日が 6 月 1 日の年の調査の値、false は前後の調査の間を直線でつないだ推計
metrics:
- name: employees
  agg: sum
  expr: employees
---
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
