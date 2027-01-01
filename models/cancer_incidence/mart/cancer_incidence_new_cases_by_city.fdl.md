---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: cancer_incidence.new_cases_by_city
title:
  ja: 市区町村別 がんの罹患数（推計）
  en: Estimated cancer incidence by municipality
description:
  ja: '1 年に新しく診断されたがんの数（上皮内がんを除く）を、市区町村（政令指定都市は区）ごとに推計したテーブルです。都道府県の男女・年齢階級別の率を、市区町村の人口に掛けて作ります。


    - 1 行が 1 つの市区町村 × 部位です。部位は全部位・胃・大腸・結腸・肺の 5 つで、全部位はほかを含み、大腸は結腸を含みます

    - 罹患数は新しい診断の数で、治療中の患者の数ではありません

    - 人口の年齢だけで決まる推計なので、検診や生活習慣による地域の差は分かりません。都道府県が市区町村別の数を公表している所では、公表値を使ってください


    推計の手順、公表値と比べた誤差、限界は、このテーブルのガイドにあります。


    出典: 厚生労働省「全国がん登録 罹患数・率」、総務省「住民基本台帳に基づく人口、人口動態及び世帯数調査」を Queria が加工して作成。'
  en: 'Estimated number of cancers newly diagnosed in one year (excluding carcinoma
    in situ), by municipality (wards for designated cities). Prefectural rates by
    sex and age group are applied to the population of each municipality.


    - Each row is one municipality × site. The five sites are all sites, stomach,
    colon and rectum, colon, and lung. All sites includes the others, and colon and
    rectum includes colon

    - Incidence counts new diagnoses, not patients under treatment

    - The estimates depend only on the age and sex of the population, so they do not
    show regional differences due to screening or lifestyle. Where a prefecture publishes
    counts by municipality, use the published counts


    The method, the errors against published counts and the limits are in the guide
    for this table.


    Source: Processed by Queria from "National Cancer Registry: Incidence and Rates"
    (Ministry of Health, Labour and Welfare) and "Survey of Population, Demographic
    Changes and Number of Households based on the Basic Resident Register" (Ministry
    of Internal Affairs and Communications).'
primary_key:
- city_code
- site_code
topics:
- がん
- 罹患数
- 医療
- 推計
columns:
- name: year
  title:
    ja: 診断年
    en: Year of diagnosis
  description:
    ja: 率は全国がん登録の最新の診断年、人口はその翌年 1 月 1 日
    en: Rates are from the latest year of diagnosis in the National Cancer Registry
      and population is as of January 1 of the following year
  dimension: time
- name: city_code
  title:
    ja: 市区町村コード
    en: Municipality code
  description:
    ja: 5 桁。政令指定都市は区のコード
    en: Five digits. Ward codes for designated cities
  entity: jp.city
- name: site_code
  title:
    ja: 部位コード
    en: Site code
  description:
    ja: ICD-10 の範囲
    en: Range of ICD-10 codes
- name: site
  title:
    ja: 部位
    en: Site
  description:
    ja: 全部位・胃・大腸（結腸と直腸）・結腸・肺。全部位のほかは誤差が大きいので目安として使う
    en: All sites, stomach, colon and rectum, colon, or lung (in Japanese). Errors
      are larger for sites other than all sites, so use them as a rough guide
  dimension: categorical
- name: new_cases
  title:
    ja: 罹患数の推計
    en: Estimated number of new cases
  description:
    ja: 100 人未満は 10 人単位、100 人以上は上 2 桁に丸めた値。人数を出さない行は NULL。足しても都道府県の公表値にならない
    en: Rounded to the nearest 10 below 100 and to two significant digits from 100.
      NULL where the count is not shown (see suppression_reason). Because of rounding
      and NULLs, the sum does not equal the published prefectural count
- name: new_cases_lower
  title:
    ja: 罹患数の幅の下限
    en: Lower end of the range of new cases
  description:
    ja: 2021 年の推計を 8 都県の市区町村の公表値と比べたとき、96% で公表値が下限と上限の間に入った
    en: When the 2021 estimates were compared with published counts for municipalities
      in eight prefectures, the published count fell between the lower and upper ends
      in 96% of cases
- name: new_cases_upper
  title:
    ja: 罹患数の幅の上限
    en: Upper end of the range of new cases
- name: suppression_reason
  title:
    ja: 人数を出さない理由
    en: Reason the count is not shown
  description:
    ja: under_10（推計が 10 人未満）、small_population（人口が 3 千人未満で誤差が大きい）。人数がある行は NULL
    en: under_10 (the estimate is below 10) or small_population (population below
      3,000, where errors are large). NULL where the count is shown
  dimension: categorical
---
# 市区町村別 がんの罹患数（推計）

1 年に新しく診断されたがんの数（上皮内がんを除く）を、市区町村（政令指定都市は区）ごとに推計したテーブルです。
部位は全部位・胃・大腸・結腸・肺の 5 つです。全部位はほかを含み、大腸は結腸を含むので、部位どうしを足さないでください。

```sql
-- 八王子市の罹患数と幅
SELECT site, new_cases, new_cases_lower, new_cases_upper
FROM population_estimates.cancer_incidence.new_cases_by_city
WHERE city_code = '13201';
```

## 推計の手順

1. 都道府県 × 部位 × 男女 × 年齢階級ごとに、全国がん登録の罹患数を住民基本台帳の人口（診断年の翌年 1 月 1 日）で割って率を出します。年齢は 5 歳階級で、85 歳以上は 1 つにまとめます
2. 率を市区町村の男女・年齢階級別の人口に掛けて足します
3. 都道府県の合計が公表の総数に一致するように、同じ割合で調整します。年齢が不詳の分もここで配ります

その後、100 人未満は 10 人単位、100 人以上は上 2 桁に丸めます。
次の行は人数を出さず、理由を suppression_reason に入れます。

- under_10: 推計が 10 人未満
- small_population: 人口が 3 千人未満。公表値との差の中央値が全部位で 23% あり、人数を示せる精度がありません

## 公表値との比較

同じ手順で 2021 年の表を作り、東京都・神奈川県・埼玉県・栃木県・宮城県・兵庫県・福岡県・沖縄県の市区町村別の公表値と比べました。
仙台市は公表値が市全体だけなので、区の比較に入れていません。

| 部位 | 差の合計 ÷ 公表値の合計 | 都県ごとの範囲 |
|---|---|---|
| 全部位 | 5.0% | 2.8〜7.2% |
| 大腸 | 9.0% | 6.9〜14.4% |
| 結腸 | 10.4% | 8.6〜16.6% |
| 胃 | 10.5% | 8.4〜18.6% |
| 肺 | 10.7% | 9.1〜14.5% |

- new_cases_lower と new_cases_upper の間に公表値が入ったのは、比べた 1,842 行の 96% です。幅は人数が少ないほど広く、20 人未満で ±55%、1,000 人以上で ±10% です
- 全部位のほかは目安です。順位づけや、1 割前後の差の比較には使えません
- 丸める前の値で、都道府県の人口あたりの率を一律に掛ける方法とも比べました。この 5 つの部位は 8 都県のすべてで差が小さくなりました。乳房・直腸・前立腺・肝臓・子宮は、一律の方法より良いと言えない県や誤差の大きい県があったので収録していません

8 都県のほかでは、公表値と比べていません。

## 使うときの注意

- 罹患数は新しい診断の数です。治療中の患者の数や、病院にかかる人の数ではありません
- 市区町村の差は、年齢と男女の構成だけから出ています。検診の受診率や生活習慣による差は入っていないので、がん対策の効果の評価には使えません
- 都道府県が市区町村別の罹患数を公表している所では、公表値を使ってください
- 丸めと人数を出さない行があるので、足しても都道府県の公表値になりません。都道府県の数は `e_stat.cancer_registry.incidence_by_age_and_prefecture_annual` にあります

出典: 厚生労働省「全国がん登録 罹患数・率」（e-Stat）、総務省「住民基本台帳に基づく人口、人口動態及び世帯数調査」を Queria が加工して作成。
