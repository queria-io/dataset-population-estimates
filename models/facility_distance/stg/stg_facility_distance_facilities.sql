{# 距離を測る先の施設の位置。施設の種類 (facility_type) ごとに 1 行が 1 施設。

   food_store           食料品店。poi の店・施設のうち、産業細分類が各種食料品 (5811)・野菜 (5821)・果実 (5822)・
                        食肉 (5831)・鮮魚 (5841)・コンビニエンスストア (5891)・ドラッグストア (6031)・
                        百貨店と総合スーパー (561) で、閉店と分かっていない店
   medical_institution  医療機関。保険医療機関の一覧 (mhlw、毎月) の医科の病院と診療所で、現存のもの。
                        歯科と薬局は含まない

   is_approximate_location は、位置が町・大字・丁目までしか決まっていない施設 (医療機関のうち、所在地の検索が
   番地・街区まで届かなかったもの)。食料品店は false。

   Python モデル (int_facility_distance_by_building) は ephemeral のモデルを ref できないので、テーブルにする。 #}

{{ config(materialized='table') }}

SELECT 'food_store' AS facility_type, latitude, longitude, FALSE AS is_approximate_location
FROM poi.places.places
WHERE latitude IS NOT NULL
  AND status <> 'closed'
  AND (
      industry_detail_code IN ('5811', '5821', '5822', '5831', '5841', '5891', '6031')
      OR industry_detail_code LIKE '561%'
  )

UNION ALL
SELECT
    'medical_institution',
    latitude,
    longitude,
    geocoding_level NOT IN ('residence_number', 'land_number', 'block_number')
FROM mhlw.health_insurance.insured_institutions
WHERE latitude IS NOT NULL
  AND fee_schedule = '医科'
  AND institution_type IN ('病院', '診療所')
  AND status = '現存'
