---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: household_income.households_by_small_area
title:
  ja: 町丁・字等別 世帯の年間収入階級別世帯数（推計）
  en: Estimated households by annual household income class and town and block area
description:
  ja: '町丁・字等（国勢調査の小地域）別に、世帯の年間収入階級（10 区分）ごとの世帯数を推計したテーブルです。縦持ちで、1 つの町丁・字等が年収階級の 10
    行になります。


    - 市区町村の中で所有の関係が同じなら、町丁・字等によらず年収の分布は同じと仮定します

    - 世帯数は 2020 年、年収の分布は 2023 年の調査で、年をまたいで組み合わせています

    - 住宅・土地統計調査は標本調査で、分布の元の値も推定値です


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Estimated number of households in each town and block area (small area of the
    national census) by annual household income class (10 classes). The table is in
    long format: one town and block area has 10 rows, one per income class.


    - Within a municipality, the income distribution is assumed to be the same in
    every town and block area with the same tenure

    - The number of households is from 2020 and the income distribution from the 2023
    survey, so data from different years are combined

    - The Housing and Land Survey is a sample survey, and the original distribution
    values are also estimates


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- key_code
- income_class_code
topics:
- 年収
- 世帯の年間収入
- 所得
- 町丁目
- 小地域
- 推計
- 商圏分析
columns:
- name: key_code
  title:
    ja: 小地域コード
    en: Small area code
  description:
    ja: 都道府県2桁 + 市区町村3桁 + 町丁・字等。e_stat の boundary.small_area_boundaries の key_code
      と同じ
    en: 2-digit prefecture + 3-digit municipality + town and block area. Same as key_code
      in boundary.small_area_boundaries of e_stat
  entity: jp.small_area
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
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
    ja: 町丁・字等の名称
    en: Town and block area name
- name: income_class_code
  title:
    ja: 世帯の年間収入階級コード
    en: Annual household income class code
  description:
    ja: 01 100万円未満 〜 11 1500万円以上の10区分（04 は欠番）。e_stat の housing_survey.households_by_income_class_and_tenure_and_city
      と同じコード
    en: 01 under 1 million yen to 11 15 million yen or more in 10 classes (04 is a
      missing number). Same codes as e_stat's housing_survey.households_by_income_class_and_tenure_and_city
- name: income_class
  title:
    ja: 世帯の年間収入階級
    en: Annual household income class
- name: income_lower
  title:
    ja: 年収階級の下限（万円）
    en: Lower limit of annual income class (ten thousand yen)
  description:
    ja: この金額以上
    en: This amount or more
- name: income_upper
  title:
    ja: 年収階級の上限（万円）
    en: Upper limit of annual income class (ten thousand yen)
  description:
    ja: この金額未満。1500万円以上の行は NULL
    en: Less than this amount. NULL for the "1500万円以上" (15 million yen or more) row
- name: households
  title:
    ja: 世帯数（推計）
    en: Number of households (estimate)
  description:
    ja: 小数第1位に丸めた値。10 階級を足しても general_households に一致しません。合計を取るときは households_exact
      を使う
    en: Value rounded to 1 decimal place. Adding up the 10 classes does not match
      general_households. Use households_exact for totals
- name: households_exact
  title:
    ja: 世帯数（推計、丸める前）
    en: Number of households (estimate, before rounding)
  description:
    ja: 年収階級を足すと general_households にちょうど一致する
    en: Adding up the annual income classes exactly matches general_households
- name: general_households
  title:
    ja: 一般世帯数
    en: Number of private households
  description:
    ja: 令和2年国勢調査の小地域集計の住宅に住む一般世帯数。年収階級の10行に同じ値が入る。秘匿で合算先の字に入った世帯は、字の下の丁目に人口で配ってあるので小数になる
    en: Number of private households living in dwellings from the small area tabulation
      of the 2020 (Reiwa 2) Population Census. The same value appears in the 10 rows
      of income classes. Households moved into a combined aza due to suppression are
      distributed by population to the chome under the aza, so the value can be a
      decimal
- name: is_secret
  title:
    ja: 秘匿の町丁・字等
    en: Suppressed town and block areas
  description:
    ja: true なら国勢調査で世帯が少なく秘匿された町丁・字等。国勢調査では世帯数が 0 だが、誰も住んでいないのではなく、その世帯は同じ市区町村の中の合算先に入っている。合算先が境界に無い字のときは、人口で配った世帯数が入る
    en: If true, a town and block area suppressed in the Population Census because
      it has few households. Its number of households in the census is 0, but this
      does not mean that no one lives there; its households are included in the area
      it was merged into within the same municipality. When the merge destination
      is an aza with no boundary, the number of households distributed by population
      is filled in
- name: households_share
  title:
    ja: 世帯の割合
    en: Share of households
  description:
    ja: households ÷ general_households。一般世帯が 0 の町丁・字等は NULL
    en: households ÷ general_households. NULL for town and block areas (small areas)
      with 0 private households
- name: local_share_ratio
  title:
    ja: 市区町村の分布で配った割合
    en: Share distributed by municipal distribution
  description:
    ja: 0〜1。その町丁・字等の世帯のうち、その市区町村 (政令指定都市は区) の分布で配った割合。一般世帯が 0 の町丁・字等は NULL
    en: 0-1. Share of households of the town and block area that were allocated using
      the distribution of its municipality (ward for designated cities). NULL for
      town and block areas with 0 private households
- name: remainder_share_ratio
  title:
    ja: 都道府県の残りの分布で配った割合
    en: Share allocated by the distribution of the rest of the prefecture
  description:
    ja: 0〜1。都道府県から住宅・土地統計調査に載る市区町村を引いた残りの分布で配った割合。1 − local_share_ratio − remainder_share_ratio
      が都道府県の分布で配った割合。一般世帯が 0 の町丁・字等は NULL
    en: 0-1. Share allocated using the distribution of the remainder after subtracting
      from the prefecture the municipalities listed in the Housing and Land Survey.
      1 − local_share_ratio − remainder_share_ratio is the share allocated using the
      prefecture distribution. NULL for town and block areas with 0 private households
metrics:
- name: households
  agg: sum
  expr: households
- name: households_exact
  agg: sum
  expr: households_exact
---
# 町丁・字等別 世帯の年間収入階級別世帯数（推計）

町丁・字等（国勢調査の小地域）別に、世帯の年間収入階級（10 区分）ごとの世帯数を推計したテーブルです。縦持ちで、1 つの町丁・字等が年収階級の 10 行になります。

町丁・字等の一般世帯（令和2年国勢調査の小地域集計、住宅に住む一般世帯）を、住宅の所有の関係で持ち家・民営借家・その他の借家（公営・UR・公社・給与住宅）に分けます。それぞれに、令和5年住宅・土地統計調査の市区町村（政令指定都市は区）の同じ所有の関係の年収分布を掛けて足します。持ち家の多い町丁・字等は年収が高めに、民営借家の多い町丁・字等は低めに出ます。年収階級を足すと町丁・字等の一般世帯数に一致します。

年収分布の取り方:
- 住宅・土地統計調査に載る市区町村（全市・特別区・政令指定都市の区と人口の多い町村）は、その市区町村の分布を使います
- 載らない町村は、都道府県の分布から、載る市区町村の分を引いた残りの分布を使います
- 所有の関係ごとの主世帯数が少ない（1,000 世帯未満）ときは、都道府県の分布を使います

local_share_ratio は市区町村の分布で配分した世帯の割合で、remainder_share_ratio は残りの分布で配分した世帯の割合です。

推計の限界:
- 市区町村の中で所有の関係が同じなら、町丁・字等によらず年収の分布は同じと仮定します。同じ市区町村の中の高級住宅地と団地の差は、所有の関係の違いの分しか出ません
- 住宅・土地統計調査には年収「不詳」の区分が無いので、年収の分からない世帯も、分かる世帯と同じ分布で配分します
- 世帯数は 2020 年、年収の分布は 2023 年の調査で、年をまたいで組み合わせています
- 住宅・土地統計調査は標本調査で、分布の元の値も推定値です
- 国勢調査で世帯が少なく秘匿された町丁・字等は世帯数が 0 で、その世帯は同じ市区町村の中の合算先（同じ字の別の丁目、字そのもの、字の外の町丁・字等）に入ります。秘匿の町丁・字等は少なく、合算先は多めに出ますが、市区町村の合計は合います。合算先が字そのもので境界に無いときは、字の下の丁目に人口で配分します。境界に丁目が 1 つも無い字の世帯は配分先が無く、集計から外れます（2020 年は小樽市の 1 字・2 世帯）
- 2020 年以降に世帯が大きく動いた地域（避難指示が解除された福島県の町村など）は、2020 年の世帯数と 2023 年の分布が食い違いやすくなります

key_code は、e_stat の境界データ boundary.small_area_boundaries の key_code と同じ体系で、地図に載せるときはそのテーブルと結合します。9 桁（字）と 11 桁（丁目）の両方を持ち、1 つの地点はどちらか一方にだけ入ります。
