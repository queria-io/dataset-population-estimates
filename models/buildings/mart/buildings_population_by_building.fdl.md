---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: buildings.population_by_building
title:
  ja: 建物別 世帯数・人口（推計）
  en: Estimated households and population by building
description:
  ja: '全国の建物 1 棟ごとに、そこに住む世帯数と人口を、国勢調査の年（2020 年・2025 年）ごとに推計したテーブルです。世帯か人口が配られた建物だけが行になります。


    - 1 行は年 × 建物です。年をまたいで足さないでください。year で 1 つの年に絞ってから集計します

    - 推計人口が 10 人未満の建物（0 人は除く）は、行・ID・位置を残し、世帯数・人口・年齢別・世帯の型の列を NULL にしています（suppressed
    が true）。町丁・字等や 250m メッシュの合計から差し引いて 1 棟の値が出ないように、10 人以上の建物も一部 NULL にしています。範囲の人口は
    buildings.population_by_mesh_250m か buildings.population_by_small_area で足してください


    - 1 棟の値は期待値で、小数になります。実際にその建物に住む人数ではありません

    - 地理院の建物は用途と階数が分からないので、住宅でない建物にも配られます

    - 建物は PLATEAU の各市区町村の調査年（2016〜2025 年）と地理院の最新の建物で、2020 年の行には 2021 年以降に建った建物（PLATEAU
    の建築年）を含めません

    - 2025 年の行は、250m メッシュの公表前なので、2020 年にメッシュに合わせたときの倍率を引き継いでいます


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。'
  en: 'Estimated number of households and population living in each building in Japan,
    for each Population Census year (2020 and 2025). Only buildings that receive households
    or population have rows.


    - Each row is a year and a building. Do not sum across years; filter year to one
    year before aggregating

    - For buildings with an estimated population under 10 (excluding 0), the row,
    ID and location are kept and the household, population, age and household type
    columns are NULL (suppressed is true). Some buildings with 10 or more are also
    NULL so that a single building cannot be derived by subtracting from small area
    or 250m mesh totals. Sum populations for an area with buildings.population_by_mesh_250m
    or buildings.population_by_small_area


    - Each value is an expected value and has decimals. It is not the actual number
    of people living in the building

    - Buildings from GSI have no usage or storeys, so they can receive people even
    when they are not residential

    - Buildings are from the survey year of each municipality in PLATEAU (2016 to
    2025) and the latest GSI buildings. The 2020 rows exclude buildings built in 2021
    or later (by the PLATEAU year of construction)

    - The 2025 rows reuse the factors from fitting to the 250m mesh in 2020, because
    the 2025 mesh data is not yet published


    The full method, accuracy and limits are in the guide for this table.'
primary_key:
- year
- gml_id
topics:
- 建物
- 人口
- 世帯
- PLATEAU
- 町丁目
- 250m メッシュ
- 推計
- 防災
columns:
- name: year
  title:
    ja: 国勢調査の年
    en: Census year
  description:
    ja: 世帯数と人口の元にした国勢調査の年（10 月 1 日現在）。2020 年（令和2年）と 2025 年（令和7年）
    en: Year of the Population Census used for households and population (as of October
      1). 2020 and 2025
- name: gml_id
  title:
    ja: 建物の gml:id
    en: Building gml:id
  description:
    ja: PLATEAU の gml_id。plateau の buildings.buildings と結合する。地理院の建物は gsi:代表点の緯度,経度（小数第
      6 位）。地理院の更新で建物の形が変わらない限り同じ ID
    en: gml_id of PLATEAU. Joins with buildings.buildings of plateau. GSI buildings
      are gsi:latitude,longitude of the representative point (6 decimal places), which
      stays the same across GSI updates unless the building shape changes
- name: building_id
  title:
    ja: PLATEAU の建物 ID
    en: PLATEAU building ID
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
  entity: jp.city
- name: key_code
  title:
    ja: 小地域コード
    en: Small area code
  description:
    ja: 建物の代表点が入る町丁・字等。e_stat の boundary.small_area_boundaries の key_code と同じ
    en: Town and block area containing the representative point of the building. Same
      as key_code in boundary.small_area_boundaries of e_stat
  entity: jp.small_area
- name: mesh_code
  title:
    ja: 250m メッシュコード
    en: 250m mesh code
  description:
    ja: 建物の代表点が入る 4 分の 1 地域メッシュ（10 桁）
    en: Quarter regional mesh (10 digits) containing the representative point of the
      building
  entity: jp.mesh
- name: latitude
  title:
    ja: 緯度
    en: Latitude
  description:
    ja: 建物の外形の上の代表点
    en: Representative point on the building outline
- name: longitude
  title:
    ja: 経度
    en: Longitude
- name: usage
  title:
    ja: 用途
    en: Use
  description:
    ja: PLATEAU の用途
    en: PLATEAU usage
- name: source
  title:
    ja: 建物の出典
    en: Building source
  description:
    ja: plateau（PLATEAU）か gsi（国土地理院最適化ベクトルタイル）
    en: plateau (PLATEAU) or gsi (Geospatial Information Authority of Japan optimized
      vector tiles)
  dimension: categorical
- name: building_class
  title:
    ja: 建て方の区分
    en: Building style category
  description:
    ja: detached（一戸建）、apartment_1_2・apartment_3_5・apartment_6_10・apartment_11_over（共同住宅の地上階数）、unknown（用途不明）、other（住宅でない用途）
    en: detached (detached house), apartment_1_2, apartment_3_5, apartment_6_10, apartment_11_over
      (number of above-ground floors of apartment buildings), unknown (use unknown),
      other (non-residential use)
  dimension: categorical
- name: storeys_above_ground
  title:
    ja: 地上階数
    en: Number of floors above ground
- name: floor_area_m2
  title:
    ja: 延床面積（㎡）
    en: Total floor area (㎡)
  description:
    ja: PLATEAU の延べ面積。無いときは外形の面積 × 地上階数（無ければ計測高さ ÷ 3m、どちらも無ければ 1 階）
    en: Total floor area of PLATEAU. If absent, footprint area × number of floors
      above ground (if absent, measured height ÷ 3m; if both absent, 1 floor)
- name: building_group
  title:
    ja: 年齢の構成を分ける建物の区分
    en: Building category used to split age composition
  description:
    ja: detached_new（2005 年以降に建った一戸建）、detached_old（1980 年以前に建った一戸建）、detached（それ以外と建築年不明の一戸建）、apartment_1_2（1〜2
      階の共同住宅）、apartment_3_over（3 階以上の共同住宅）、other（それ以外の建物）
    en: detached_new (detached houses built in 2005 or later), detached_old (detached
      houses built in 1980 or earlier), detached (other detached houses and those
      with unknown construction year), apartment_1_2 (apartment buildings of 1-2 floors),
      apartment_3_over (apartment buildings of 3 floors or more), other (other buildings)
  dimension: categorical
- name: households
  title:
    ja: 世帯数（推計）
    en: Number of households (estimate)
  description:
    ja: 小数第2位に丸めた値。合計を取るときは households_exact を使う
    en: Value rounded to 2 decimal places. Use households_exact for totals
- name: population
  title:
    ja: 人口（推計）
    en: Population (estimate)
  description:
    ja: 小数第2位に丸めた値。合計を取るときは population_exact を使う
    en: Value rounded to 2 decimal places. Use population_exact for totals
- name: households_exact
  title:
    ja: 世帯数（推計、丸める前）
    en: Number of households (estimate, before rounding)
  description:
    ja: 町丁・字等で足すと国勢調査の住宅の建て方別の主世帯数の合計に一致する
    en: Summed over town and block areas, matches the total of the Population Census
      number of principal households by type of dwelling building
- name: population_exact
  title:
    ja: 人口（推計、丸める前）
    en: Population (estimate, before rounding)
  description:
    ja: 町丁・字等で足すと国勢調査の人口に一致する
    en: Summed over town and block areas, matches the Population Census population
- name: population_under_15
  title:
    ja: 15歳未満の人口（推計）
    en: Population under 15 (estimate)
  description:
    ja: population_exact × 町丁・字等の建物の区分の 15 歳未満の割合
    en: population_exact × share under age 15 in the building category of the town
      and block area
- name: population_15_64
  title:
    ja: 15〜64歳の人口（推計）
    en: Population aged 15-64 (estimate)
- name: population_65_over
  title:
    ja: 65歳以上の人口（推計）
    en: Population aged 65 and over (estimate)
- name: population_75_over
  title:
    ja: 75歳以上の人口（推計）
    en: Population aged 75 and over (estimate)
  description:
    ja: population_65_over の内数
    en: Included in population_65_over
- name: households_one_person
  title:
    ja: 1 人世帯の数（推計）
    en: Number of 1-person households (estimate)
  description:
    ja: households_exact × 町丁・字等の建物の区分の 1 人世帯の割合
    en: households_exact × share of 1-person households in the building category of
      the town and block area
- name: households_with_65_over
  title:
    ja: 65 歳以上の世帯員のいる世帯の数（推計）
    en: Number of households with members aged 65 and over (estimate)
  description:
    ja: households_exact × 町丁・字等の建物の区分の 65 歳以上の世帯員のいる世帯の割合
    en: households_exact × share of households with members aged 65 or over in the
      building category of the town and block area
- name: allocation
  title:
    ja: 世帯の配り方
    en: How households are distributed
  description:
    ja: building_class（同じ建て方の建物）、similar_buildings（同じ建て方と似た建物）、residential（住宅の建物）、unknown_usage（用途不明の建物）、any_building（すべての建物）。複数が重なった建物は先の順で最初のもの
    en: building_class (buildings of the same construction type), similar_buildings
      (buildings of the same and similar construction types), residential (residential
      buildings), unknown_usage (buildings of unknown use), any_building (all buildings).
      A building matching more than one is assigned the first in this order
  dimension: categorical
- name: suppressed
  title:
    ja: 人数を隠した建物
    en: Suppressed
  description:
    ja: true の行は、世帯数・人口・年齢別・世帯の型の列が NULL。推計人口が 10 人未満の建物と、差し引きで値が出ないように足した建物
    en: When true, the household, population, age and household type columns are NULL.
      Buildings with an estimated population under 10, and buildings added so that
      values cannot be derived by subtraction
---
# 建物別 世帯数・人口（推計）

全国の建物 1 棟ごとに、そこに住む世帯数と人口を、国勢調査の年（2020 年・2025 年）ごとに推計したテーブルです。1 行は年 × 建物で、世帯か人口が配られた建物だけが行になります。年をまたいで足さないでください。建物は PLATEAU（3D 都市モデル）と国土地理院最適化ベクトルタイルの建物です。PLATEAU のある市区町村は PLATEAU の建物を使い、PLATEAU に無い建物（PLATEAU が市区町村の一部しか覆っていない所や、調査の後に建った建物）を地理院の建物で補います。PLATEAU の無い市区町村は地理院の建物だけを使います。地理院の建物は用途が不明の建物として扱い、延床面積に住宅らしさの重みを掛けて配ります。重みは、PLATEAU の建物と重なる地理院の建物を手本に、種別・建築面積・周りの混み具合（同じ 1km 区画の建物の数）・周りとの大きさの比の組ごとに、PLATEAU で住宅だった割合として求めます（大きな工場・倉庫などは小さくなります）。地理院の建物は、外形の重心が町丁・字等の中にあり、PLATEAU の建物と重ならない 20㎡ 以上の普通建物・堅ろう建物・高層建物で、地上階数は種別から当てます（普通建物 2 階、堅ろう建物 4 階、高層建物 12 階）。

推計人口が 10 人未満の建物（0 人は除く）は、行・ID・位置・建物の属性を残し、世帯数・人口・年齢別・世帯の型の列を NULL にします（suppressed が true）。2020 年では人口のある建物の約 98% がこれに当たり、値が残るのは約 100 万棟（人口の約 26%）です。町丁・字等の合計（buildings.population_by_small_area と国勢調査）や 250m メッシュの合計（buildings.population_by_mesh_250m）から、値の分かる建物を差し引いて 1 棟の値が出ないように、隠す建物が 1 棟だけの町丁・字等 × 建物の種類、町丁・字等、250m メッシュには、人口のいちばん少ない隠していない建物を 1 棟足して隠します。駅から半径 500m のような範囲の人口は、250m メッシュの表で足してください。

町丁・字等（国勢調査の小地域）の住宅の建て方別の主世帯数（令和2年・令和7年国勢調査）を、同じ町丁・字等の同じ建て方の建物に配ります。一戸建（PLATEAU の用途が住宅・店舗等併用住宅・作業所併用住宅の建物）には 1 棟に同じ数ずつ、共同住宅（共同住宅・店舗等併用共同住宅）には地上階数の区分（1〜2 階・3〜5 階・6〜10 階・11 階以上）ごとに延床面積の比で配ります。同じ建て方の建物が世帯に比べて少ないとき（一戸建は棟数が世帯数の 8 割未満、共同住宅は延床面積が 1 世帯 20㎡ 未満。用途の調べが一部の建物だけの市区町村や、共同住宅が住宅として登録された市区町村で起きる）は、似た建物も加えて延床面積の比で配ります。似た建物は、共同住宅なら階数の区分が合う 3 階以上の住宅、どの建て方でも用途が不明の建物（町丁・字等の建物の 2 割以上が用途不明のときだけ）です。町丁・字等にその建て方の建物が無いときは、住宅の建物（建て方を問わない）、用途が不明の建物、すべての建物の順で、最初に見つかった建物に延床面積の比で配ります。

人口は、配った世帯数に一戸建と共同住宅の 1 世帯あたり人員の重みを掛け、町丁・字等の人口に合わせて配ります。重みは都道府県ごとに、主世帯の 9 割以上が一戸建（または共同住宅）の町丁・字等の人口 ÷ 主世帯数で求めます。町丁・字等で足すと、世帯数は国勢調査の建て方別の主世帯数の合計に、人口は国勢調査の人口に一致します。世帯の無い町丁・字等の人口（施設の入所者など）は、その町丁・字等の建物に延床面積の比で配ります。

最後に、2020 年の人口を 250m メッシュの人口（令和2年国勢調査）にも近づけます。メッシュごとの人口に合わせる倍率を掛けてから町丁・字等の人口に合わせ直す、を 10 回繰り返します（1 回の倍率は 1/4〜4 倍まで）。世帯数は人口と同じ倍率で動かし、町丁・字等の世帯数の合計に合わせ直します。町丁・字等の合計は国勢調査に一致したままで、250m メッシュの合計は国勢調査とほぼ一致します（WAPE 6%）。

2025 年は 250m メッシュがまだ公表されていないので、2020 年にメッシュに合わせたときの建物ごとの倍率（合わせた後 ÷ 合わせる前）を 2025 年の値に掛け、町丁・字等の人口に合わせ直します。2020 年に無かった建物の倍率は 1 です。

町丁・字等は令和2年の境界です。令和7年の町丁・字等は、コードが同じなら同じ町丁・字等に移します（人口の 98.4%）。コードが変わった町丁・字等は、対応の付かなかった令和2年の町丁・字等へ、同じ町丁・字等（9 桁）、同じ市区町村、同じ都道府県の順にまとめ、令和2年の人口の比で割ります（それぞれ人口の 0.4%・0.5%・0.7%。浜松市の区の再編など）。2020 年の行には、PLATEAU の建築年が 2021 年以降の建物を含めません。

年齢 4 区分（15 歳未満・15〜64 歳・65 歳以上・75 歳以上）の人口は、町丁・字等の男女・5 歳階級別人口（その年の国勢調査）を建物の区分（building_group）ごとに分けて求めます。区分は、一戸建を建築年で 3 つ（2005 年以降・1981〜2004 年と建築年不明・1980 年以前）、共同住宅を 2 つ（1〜2 階・3 階以上）、それ以外の建物を 1 つにした 6 つです。区分ごとの年齢の構成の目安（全国で 1 つ）から始め、町丁・字等ごとに、男女・年齢別の人口と区分ごとの人口の両方に合うように交互に合わせます（反復比例調整、4 回）。全国の目安を合わせた結果から作り直し、これを 3 回繰り返します。同じ町丁・字等の同じ区分の建物は、年齢の割合が同じになります。町丁・字等で足すと、国勢調査の年齢別人口（年齢不詳を除いた割合で町丁・字等の人口に合わせた値）に一致します。年齢の内訳が無い町丁・字等は市区町村の割合を使います。

推計の限界:
- 1 棟の値は期待値で、小数になります。実際にその建物に住む人数ではありません
- 同じ町丁・字等の同じ建て方の一戸建は、どれも同じ世帯数になります。空き家や広さの違いは入りません
- 延床面積は、延べ面積が無い市区町村では外形の面積 × 地上階数で代わりにしています。地上階数が無ければ計測高さ ÷ 3m を使います
- 地理院の建物は用途と階数が分からないので、住宅でない建物にも配られます。タイルの境をまたぐ建物はタイルごとに別の行になります。地理院の建物の gml_id は代表点の経緯度で、地理院の更新で建物の形が変わらない限り変わりません
- 建物は PLATEAU の各市区町村の調査年（2016〜2025 年）と地理院の最新の建物で、国勢調査の年とずれます。地理院の建物と建築年の無い PLATEAU の建物はどちらの年にも使うので、2020 年の行でも 2021 年以降に建った建物に配られることがあり、取り壊された建物に配られることがあります
- 2025 年の値は 250m メッシュで答え合わせできていません。精度は 2020 年の値です
- 国勢調査で秘匿された町丁・字等は値が 0 で、その世帯と人口は合算先の町丁・字等の建物に入ります
- 寮・社宅・病院・施設に住む人は、建物の用途によっては住宅でない建物に配られず、同じ町丁・字等の住宅に入ります

mesh_code は建物の代表点が入る 4 分の 1 地域メッシュ（250m）で、国勢調査の 250m メッシュの表と結合できます。

市区町村ごとの覆い具合と精度は buildings.accuracy_by_city にあります。

精度（2020 年）: 250m メッシュに合わせる前の推計を、国勢調査の 250m メッシュ人口と比べると、PLATEAU が人口の 98% 以上を覆う 315 市区町村で、メッシュの誤差の合計 ÷ 人口（WAPE）の中央値は 15%、相関係数の中央値は 0.95 でした。250m メッシュに合わせる効果は、同じ方法で 500m メッシュに合わせて 250m メッシュで測って確かめました。WAPE の中央値は 15% から 14% に、人口で重みを付けた値は 19.8% から 18.5% に下がり、452 市区町村のうち 360 で良くなりました。250m メッシュより細かい分け方の誤差は、比べる公表値が無いので測れていません。地理院の建物で補うと、PLATEAU が人口の 9 割未満しか覆っていない 48 市区町村の WAPE（人口で重み付け）は 62% から 26% に下がりました。別荘の多い市町村、自衛隊の施設（PLATEAU に建物が無い）のある市町村は誤差が大きくなります。PLATEAU の無い 1,442 市区町村（地理院の建物だけ）では、人口で重み付けした WAPE は 21.9%（PLATEAU のある市区町村は 15.7%）、相関係数は 0.94 でした。住宅らしさの重みを掛けない場合は 26.6% でした（250m メッシュに合わせる前。メッシュの人口の 95% 以上が 1 つの市区町村のメッシュで比較）。地理院の建物には用途が無いので、住宅らしさの重みが小さくても、住宅でない建物にも配られます。

年齢の精度: 推計の年齢別人口を 250m メッシュで足して国勢調査の 250m メッシュの年齢別人口と比べると、WAPE は 65 歳以上 18.4%、15 歳未満 20.5%、75 歳以上 25.1% でした。町丁・字等の割合をどの建物にも同じに使った場合（18.8%・20.6%・25.5%）より小さく、建築年の分かる一戸建の多い 176 市区町村では 65 歳以上が 19.8% から 19.1% に下がりました。男女別では、65 歳以上の男 18.1%（同じ割合なら 18.5%）・女 20.4%（20.7%）、75 歳以上の男 24.5%（25.0%）・女 28.1%（28.5%）、15 歳未満の男 22.7%（22.8%）・女 22.9%（23.0%）です。男女・5 歳階級の割合は buildings.population_share_by_age にあります。

世帯の型: 世帯人員・家族類型・6 歳未満／18 歳未満／65 歳以上の世帯員のいる世帯の割合を、年齢と同じ建物の区分と方法で分けます（buildings.household_share_by_type）。この表には 1 人世帯（households_one_person）と 65 歳以上の世帯員のいる世帯（households_with_65_over）を載せています。250m メッシュの一般世帯数の内訳と比べた WAPE は、65 歳以上の世帯員のいる世帯 17.1%（町丁・字等の割合をどの建物にも同じに使うと 17.9%）、核家族世帯 9.2%（9.7%）、4 人世帯 18.7%（19.3%）、6 歳未満の世帯員のいる世帯 26.4%（26.5%）でした。1 人世帯は 20.7%（20.5%）で、同じ割合を使うよりわずかに大きくなりました。
