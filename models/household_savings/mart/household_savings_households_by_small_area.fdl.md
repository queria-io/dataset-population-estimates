---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: household_savings.households_by_small_area
title:
  ja: 町丁・字等別 世帯の貯蓄現在高の階級別世帯数（推計）
  en: Estimated households by savings class and town and block area
description:
  ja: '町丁・字等（国勢調査の小地域）別に、世帯の貯蓄現在高の 3 区分（300 万円未満・300〜2000 万円・2000 万円以上）ごとの世帯数を推計したテーブルです。縦持ちで、1
    つの町丁・字等が 3 行になります。


    - 市区町村の合計は household_savings.households_by_city に一致します

    - 同じ市区町村の中の差は、持ち家・民営借家・公的な借家・給与住宅の構成の違いだけから計算した目安です

    - 町丁・字等ごとの貯蓄の公表値は無く、誤差は確かめられていません。1 つの町丁・字等の実際の貯蓄としては使えません


    推計の手順、精度、使うときの注意の全文は、このテーブルのガイドにあります。'
  en: 'Estimated number of households in each town and block area (small area of the
    national census) by savings class: under 3 million yen, 3 to 20 million yen, and
    20 million yen or more. The table is in long format: one area has 3 rows.


    - Totals by municipality match household_savings.households_by_city.

    - Differences within a municipality are a rough guide, calculated only from the
    mix of owned, privately rented, publicly rented and company housing.

    - No savings values are published for town and block areas, so the error could
    not be checked. Do not use a value as the actual savings of one area.


    The full method, accuracy and notes are in the guide for this table.'
primary_key:
- area_code
- savings_class_code
topics:
- 貯蓄
- 貯蓄現在高
- 資産
- 世帯数
- 町丁目
- 小地域
- 推計
- 商圏分析
columns:
- name: area_code
  title:
    ja: 小地域コード
    en: Small area code
  description:
    ja: 令和7年国勢調査の町丁・字等のコード。9桁か11桁。丁目が全部秘匿の字は、字の9桁の行になる
    en: Code of the town and block area in the 2025 Population Census, 9 or 11 digits.
      9 digits when all blocks in a town are suppressed
  entity: jp.small_area
- name: city_code
  title:
    ja: 市区町村コード
    en: Municipality code
  description:
    ja: 5桁。政令指定都市は市のコード、東京都の特別区は区のコード
    en: 5 digits. The code of the city for designated cities, and the code of the
      ward for the special wards of Tokyo
  entity: jp.city
- name: prefecture
  title:
    ja: 都道府県名
    en: Prefecture name
- name: city_and_county
  title:
    ja: 市区町村名
    en: Municipality name
  description:
    ja: 町村は郡の名前から始まる
    en: Names of towns and villages start with the county name
- name: area_name
  title:
    ja: 町丁・字等の名称
    en: Town and block area name
  description:
    ja: 市区町村名から始まる
    en: Starts with the municipality name
- name: savings_class_code
  title:
    ja: 貯蓄現在高の階級コード
    en: Savings class code
  description:
    ja: 1 300万円未満、2 300～2000万円、3 2000万円以上
    en: 1 under 3 million yen, 2 3 to 20 million yen, 3 20 million yen or more
- name: savings_class
  title:
    ja: 貯蓄現在高の階級
    en: Savings class
- name: savings_lower
  title:
    ja: 貯蓄現在高の階級の下限
    en: Lower limit of savings class
  description:
    ja: 単位は万円。この金額以上
    en: In 10,000 yen. This amount or more
- name: savings_upper
  title:
    ja: 貯蓄現在高の階級の上限
    en: Upper limit of savings class
  description:
    ja: 単位は万円。この金額未満。2000万円以上の行は NULL
    en: In 10,000 yen. Less than this amount. NULL for the 20 million yen or more
      class
- name: households
  title:
    ja: 世帯数（推計）
    en: Number of households (estimate)
  description:
    ja: 小数第1位に丸めた値。合計を取るときは households_exact を使う
    en: Value rounded to 1 decimal place. Use households_exact for totals
- name: households_exact
  title:
    ja: 世帯数（推計、丸める前）
    en: Number of households (estimate, before rounding)
  description:
    ja: 3 区分を足すと general_households に一致する
    en: The sum of the 3 classes matches general_households
- name: general_households
  title:
    ja: 一般世帯数
    en: Number of private households
  description:
    ja: 令和7年国勢調査の一般世帯数。3 区分の行に同じ値が入る
    en: Number of private households in the 2025 Population Census. The same value
      is in the 3 rows of an area
- name: is_secret
  title:
    ja: 秘匿の町丁・字等
    en: Suppressed town and block areas
  description:
    ja: true なら世帯が少なく国勢調査で秘匿された町丁・字等。世帯数は 0 で、世帯は同じ市区町村の別の町丁・字等に入っている
    en: If true, the census suppressed this area because it has few households. Its
      value is 0 and its households are in another area
- name: households_share
  title:
    ja: 世帯の割合
    en: Share of households
  description:
    ja: 0〜1。households_exact ÷ general_households。一般世帯が 0 の町丁・字等は NULL
    en: 0-1. households_exact ÷ general_households. NULL for areas with 0 private
      households
- name: city_households_share
  title:
    ja: 市区町村の世帯の割合
    en: Share of households in the municipality
  description:
    ja: 0〜1。同じ区分の、市区町村全体の割合。households_share との差が、所有の関係から付けた差
    en: 0-1. Share of the same class in the whole municipality. The difference from
      households_share comes from housing tenure
- name: owned_share
  title:
    ja: 持ち家の割合
    en: Share of owned dwellings
  description:
    ja: 0〜1。持ち家・民営借家・公的な借家・給与住宅に住む世帯に占める持ち家の割合。一般世帯が 0 なら NULL
    en: 0-1. Owned dwellings among owned, privately rented, publicly rented and company
      housing. NULL with 0 private households
metrics:
- name: households
  agg: sum
  expr: households
- name: households_exact
  agg: sum
  expr: households_exact
---
# 町丁・字等別 世帯の貯蓄現在高の階級別世帯数（推計）

町丁・字等（国勢調査の小地域）別に、世帯の貯蓄現在高の 3 区分（300 万円未満・300〜2000 万円・2000 万円以上）ごとの世帯数を推計したテーブルです。縦持ちで、1 つの町丁・字等が 3 行になります。

同じ市区町村の中の差は、持ち家か借家かなど、住宅の所有の関係の違いだけから計算した目安です。町丁・字等ごとの貯蓄の公表値は無く、誤差は確かめられていません。

## 推計の手順

1. 2024年全国家計構造調査の全国の値から、持ち家・民営借家・公的な借家（公営・都市再生機構・公社）・給与住宅に住む世帯の、3 区分の割合を求めます。調査は所有の関係別には平均の貯蓄額だけを公表しているので、全世帯の 19 階級の割合を、平均がその額に一致するまで貯蓄の多い階級か少ない階級に寄せます
2. 町丁・字等の所有の関係の構成比（令和7年国勢調査）を掛けて足し、一般世帯数を掛けます。間借り・住宅以外・不詳の世帯は構成比に入れません
3. 市区町村ごとに、3 区分の合計が `household_savings.households_by_city` に、町丁・字等の合計が一般世帯数に一致するまで、比例で交互に合わせます

1 で求めた全国の割合は次のとおりです。

| 住宅の所有の関係 | 平均の貯蓄現在高 | 300 万円未満 | 300〜2000 万円 | 2000 万円以上 |
|---|---|---|---|---|
| 持ち家 | 1,858 万円 | 28% | 45% | 28% |
| 民営借家 | 803 万円 | 57% | 31% | 11% |
| 公的な借家 | 571 万円 | 67% | 25% | 8% |
| 給与住宅 | 1,378 万円 | 39% | 41% | 20% |

## 精度

市区町村の合計の精度は、`household_savings.households_by_city` のガイドにあります。

市区町村の中の差は、公表値が無いので直接は確かめられません。代わりに、人口 15 万以上の市を町丁・字等に見立てて、同じ都道府県の中の市の差を所有の関係だけから計算し、全国家計構造調査の市の公表値と比べました。

| 調査年 | 市の数 | 誤差の 2 乗和（差を付けない場合を 1 とする） |
|---|---|---|
| 2019 年 | 140 | 1.06 |
| 2024 年 | 142 | 0.98 |

所有の関係で差を付けても、差を付けない場合とほとんど変わりませんでした。市の公表値は標本のぶれが大きく、同じ都道府県の市どうしは所有の関係の差が小さいので、この比較だけでは町丁・字等の差が正しいとも誤りとも言えません。

## 使うときの注意

- 1 つの町丁・字等の値を、その場所の実際の貯蓄として扱わないでください。複数の町丁・字等を足した商圏などの目安に使います
- 所有の関係の構成が同じ町丁・字等は、同じ市区町村の中では同じ割合になります。持ち家の価格、年齢、収入の違いは入っていません
- 国勢調査で秘匿になった町丁・字等（`is_secret`）は 0 世帯で、その世帯は同じ市区町村の中の別の町丁・字等に入っています
- 町丁・字等のコードは令和7年国勢調査のものです。令和2年の境界（e_stat の `boundary.small_area_boundaries` の `key_code`）と同じコードの町丁・字等に、一般世帯の 98% があります。区の再編があった浜松市などは一致しません
