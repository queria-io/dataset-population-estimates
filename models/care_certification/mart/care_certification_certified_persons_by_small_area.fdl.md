---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: care_certification.certified_persons_by_small_area
title:
  ja: 町丁・字等別 要介護・要支援の認定者数（推計）
  en: Estimated number of people certified for long-term care by small area
description:
  ja: '65 歳以上（第 1 号被保険者）で要支援・要介護の認定を受けている人の数を、町丁・字等ごとに推計したテーブルです。2024 年度末の認定者数を、2025
    年国勢調査の年齢別の人口で町丁・字等に配ります。


    - 1 行が 1 つの町丁・字等です。要介護度別の内訳はありません

    - 介護保険施設に住む人を人口から分けて計算し、certified_persons には施設に住む人を数えません。施設に住む人の数は facility_residents_65_over
    です

    - 町丁・字等 1 つずつの誤差は確かめていません。中央値が 16.5 人（0 人の町丁・字等を除く）と小さいので、いくつかの町丁・字等を合計して使ってください


    推計の手順、精度、限界の全文は、このテーブルのガイドにあります。


    出典: 総務省統計局「令和7年国勢調査」（小地域集計）、「令和2年国勢調査」（境界データ）、厚生労働省「介護保険事業状況報告（年報）」「介護サービス情報公表システム」を
    Queria が加工して作成。'
  en: 'Estimated number of people aged 65 and over (Category 1 insured persons) certified
    as needing support or long-term care, by town and block area. The number certified
    at the end of fiscal year 2024 is allocated to small areas using population by
    age in the 2025 Population Census.


    - Each row is one town and block area. There is no breakdown by care level

    - People living in long-term care insurance facilities are separated from the
    population, and certified_persons does not place anyone in the facilities. Their
    number is facility_residents_65_over

    - The error of individual small areas has not been checked. The median is only
    16.5 people (excluding small areas with 0), so sum several small areas before
    use


    The full method, accuracy and limits are in the guide for this table.


    Source: Processed by Queria from "2025 Population Census" (small area tabulations)
    and "2020 Population Census" (boundary data) (Statistics Bureau), and "Report
    on Long-Term Care Insurance Operation (Annual)" and "Long-Term Care Service Information
    Publication System" (Ministry of Health, Labour and Welfare).'
primary_key:
- key_code
topics:
- 介護
- 要介護認定
- 高齢者
- 町丁目
- 推計
temporal_coverage:
  start: '2025'
  end: '2025'
columns:
- name: key_code
  title:
    ja: 小地域コード
    en: Small area code
  description:
    ja: 2025 年国勢調査の町丁・字等のコード（9 桁または 11 桁）。丁目に分かれる町は丁目の行だけ
    en: Town and block area code of the 2025 Population Census (9 or 11 digits). Towns
      divided into blocks have only the block rows
  entity: jp.small_area
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
  description:
    ja: 政令指定都市は区
    en: Wards for designated cities
  entity: jp.city
- name: prefecture
  title: 都道府県名
- name: city_and_county
  title: 市区町村名
  description: 政令指定都市は市と区、町村は郡を含む
- name: area_name
  title: 町丁・字等の名前
  description: 市区町村名を含む
- name: certified_persons
  title:
    ja: 認定者数（推計）
    en: Certified people (estimate)
  description: 要支援 1・2 と要介護 1〜5 の合計。第 1 号被保険者だけで、40〜64 歳の第 2 号被保険者は含まない。介護保険施設に住む人は数えず、保険者の認定者の全員を施設の外の人口に配る
- name: population_65_over
  title: 65 歳以上の人口
  description: 2025 年国勢調査。介護保険施設に住む人を含む。秘匿された町丁・字等は 0
- name: facility_residents_65_over
  title: 介護保険施設に住む 65 歳以上の人（推計）
  description: 施設の定員から推計。population_65_over の内数
metrics:
- name: certified_persons
  agg: sum
  expr: certified_persons
- name: population_65_over
  agg: sum
  expr: population_65_over
---
# 町丁・字等別 要介護・要支援の認定者数（推計）

65 歳以上（第 1 号被保険者）で要支援・要介護の認定を受けている人の数を、町丁・字等ごとに推計したテーブルです。1 行が 1 つの町丁・字等です。

作り方:
1. 介護保険施設（介護老人福祉施設、地域密着型介護老人福祉施設入所者生活介護、介護老人保健施設、介護医療院）を、位置で町丁・字等に割り当て、定員を合計します。国勢調査の施設等の世帯人員が分かる町丁・字等では、それを上限にします。定員が公表されていない施設は、同じ種類の施設の全国の中央値を使います
2. 施設に住む人の年齢を、その保険者の要介護 3〜5 の認定者の年齢構成で分け、町丁・字等の年齢別の人口から引きます
3. 残りの人口に、保険者ごとの年齢 6 階級（65〜69 歳から 90 歳以上まで）の率を掛けます。率は、保険者の認定者の全員を、施設に住む人を引いた人口で割った値です。町丁・字等の値を保険者ごとに合計すると、公表された認定者数にほぼ一致します

時点: 認定者数は 2024 年度末、人口は 2025 年 10 月 1 日、施設はビルドした時点の一覧です。

使い方と限界:
- 認定者は、施設に入る前の住所の市区町村に数えられることがあり（住所地特例）、施設の場所ごとの認定者数は公表されていません。そのため施設に住む人には認定者を割り当てず、施設に住む人の分も含めた認定者の全員を、施設の外に住む人に配っています。施設の多い町丁・字等の値を見るときは facility_residents_65_over も確かめてください
- 町丁・字等 1 つずつの誤差は、比べられる公表値が無いので確かめていません。中央値が 16.5 人（0 人の町丁・字等を除く）と小さいので、地区や圏域の大きさに合計して使ってください
- 認定率の地域差のうち、年齢と施設で説明できない部分（所得、世帯の形、申請のしやすさなど）は入っていません。同じ保険者の中では、同じ年齢の人の認定率がどこでも同じとみなします
- 秘匿された町丁・字等の人口は 0 で、その分の認定者は入りません。全国の合計は 7,068,851 人で、公表値 7,075,896 人の 99.9% です
- 住民票を残して町の外に住む人が多い福島県富岡町などの 47 の町丁・字等では、認定者数が 65 歳以上の人口を超えます
- 施設を割り当てるときの境界は 2020 年国勢調査のものです。2025 年までにコードが変わった町丁・字等では、施設に住む人を引けず facility_residents_65_over が 0 になります

精度: 地区・圏域・区ごとの認定者数を公表している 12 の市で、公表値との差（WAPE）を比べました。左が 65 歳以上の人口に市の認定率を一律に掛けた場合、右がこの表の方法です。

| 市 | 一律の率 | この表の方法 |
| --- | --- | --- |
| 鹿児島市 | 7.04% | 5.01% |
| 高松市 | 9.38% | 5.66% |
| 長野市 | 7.00% | 4.49% |
| 成田市 | 8.82% | 7.85% |
| 静岡市 | 5.95% | 5.67% |
| 福岡市 | 8.84% | 8.08% |
| 名古屋市（区） | 5.25% | 4.78% |
| 札幌市（区） | 4.18% | 3.49% |
| 神戸市（区） | 9.43% | 7.42% |
| 大阪市（区） | 10.33% | 7.79% |
| 横浜市（区） | 4.54% | 4.70% |
| 京都市（区） | 3.24% | 3.95% |

横浜市と京都市の区では、一律の率のほうが公表値に近くなりました。

出典: 総務省統計局「令和7年国勢調査」（小地域集計）、「令和2年国勢調査」（境界データ）、厚生労働省「介護保険事業状況報告（年報）」「介護サービス情報公表システム」を Queria が加工して作成。

## English

Estimated number of people aged 65 and over (Category 1 insured persons) certified as needing support or long-term care, by town and block area. Each row is one town and block area.

Method:
1. Long-term care insurance facilities (welfare facilities, community-based welfare facilities, health facilities, and integrated medical and care facilities) are assigned to small areas by location, and their capacity is summed. Where the census gives the number of members of institutional households, it is used as the upper limit. Facilities without a published capacity use the national median for the same type
2. Residents are divided by age using the age mix of people certified at care levels 3 to 5 of the insurer, and subtracted from the population by age of the small area
3. The remaining population is multiplied by the insurer's rate for six age classes (65-69 to 90 and over). The rate is all certified people of the insurer divided by the population excluding facility residents. The sum of small areas for each insurer almost equals the published number

Reference dates: certified people are as of the end of fiscal year 2024, population is as of October 1, 2025, and facilities are from the list at build time.

Use and limits:
- Certified people may be counted in the municipality where they lived before entering a facility (special rule for the place of residence), and the number by facility location is not published. For this reason no certified people are placed in facilities, and all certified people, including those in facilities, are allocated to people living outside facilities. Check facility_residents_65_over when you look at small areas with many facility places
- The error of individual small areas has not been checked because there are no published values to compare with. The median is only 16.5 people (excluding small areas with 0), so sum to districts before use
- Regional differences in certification that age and facilities do not explain (income, household type, ease of application) are not included. Within an insurer, people of the same age are assumed to have the same rate everywhere
- Suppressed small areas have a population of 0, and the certified people for them are not included. The national total is 7,068,851, which is 99.9% of the published 7,075,896
- In 47 small areas, such as in Tomioka Town, Fukushima, where many registered residents live elsewhere, the number exceeds the population aged 65 and over
- Facilities are assigned with 2020 Population Census boundaries. In small areas whose code changed by 2025, facility residents cannot be subtracted and facility_residents_65_over is 0

Accuracy: compared with the numbers published by district or ward in 12 cities (WAPE). "Flat rate" multiplies the population aged 65 and over by the rate of the city.

| City | Flat rate | This table |
| --- | --- | --- |
| Kagoshima | 7.04% | 5.01% |
| Takamatsu | 9.38% | 5.66% |
| Nagano | 7.00% | 4.49% |
| Narita | 8.82% | 7.85% |
| Shizuoka | 5.95% | 5.67% |
| Fukuoka | 8.84% | 8.08% |
| Nagoya (wards) | 5.25% | 4.78% |
| Sapporo (wards) | 4.18% | 3.49% |
| Kobe (wards) | 9.43% | 7.42% |
| Osaka (wards) | 10.33% | 7.79% |
| Yokohama (wards) | 4.54% | 4.70% |
| Kyoto (wards) | 3.24% | 3.95% |

In the wards of Yokohama and Kyoto, the flat rate was closer to the published values.

Source: Processed by Queria from "2025 Population Census" (small area tabulations) and "2020 Population Census" (boundary data) (Statistics Bureau), and "Report on Long-Term Care Insurance Operation (Annual)" and "Long-Term Care Service Information Publication System" (Ministry of Health, Labour and Welfare).
