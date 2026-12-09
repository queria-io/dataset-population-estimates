{# 市区町村ごとに、昼間人口を「その場に残る人」と「そこで働く・学ぶ人」に分けた公表値。
   population_by_mesh_1km と population_by_small_area の両方がこの 2 つを配る。

     staying      = A6101 + 不詳 (= A1101 − A6101 − A6102 − A6103 − A6104)
     commuting_in = A6102 + A6105 + A6106

   staying + commuting_in は公表昼間人口 A6107 に一致する (令和2年は 1,913 件中 1,911 件。
   残り 2 件は令和2年時点で存在しない浜松市の新設区で、内訳が無いので落ちる)。 #}

WITH municipal AS (
    SELECT
        city_code,
        MAX(CASE WHEN item_code = 'A1101' THEN value END) AS nighttime_official,
        MAX(CASE WHEN item_code = 'A6101' THEN value END) AS not_commuting,
        MAX(CASE WHEN item_code = 'A6102' THEN value END) AS commuting_within,
        MAX(CASE WHEN item_code = 'A6103' THEN value END) AS outflow_in_pref,
        MAX(CASE WHEN item_code = 'A6104' THEN value END) AS outflow_other_pref,
        MAX(CASE WHEN item_code = 'A6105' THEN value END) AS inflow_in_pref,
        MAX(CASE WHEN item_code = 'A6106' THEN value END) AS inflow_other_pref,
        MAX(CASE WHEN item_code = 'A6107' THEN value END) AS daytime_official
    FROM {{ ref('stg_municipal') }}
    GROUP BY city_code
)

SELECT
    city_code,
    daytime_official,
    not_commuting
    + (nighttime_official - (not_commuting + commuting_within + outflow_in_pref + outflow_other_pref)) AS staying,
    commuting_within + inflow_in_pref + inflow_other_pref AS commuting_in
FROM municipal
WHERE nighttime_official IS NOT NULL
    AND not_commuting IS NOT NULL
    AND commuting_within IS NOT NULL
    AND outflow_in_pref IS NOT NULL
    AND outflow_other_pref IS NOT NULL
    AND inflow_in_pref IS NOT NULL
    AND inflow_other_pref IS NOT NULL
