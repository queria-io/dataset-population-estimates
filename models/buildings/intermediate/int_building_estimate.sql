{{ config(database='scratch') }}
{# 建物 1 棟ごとの世帯数と人口の推計 (公開の表 buildings_population_by_building が値を隠す前)。全国 (PLATEAU の建物と、PLATEAU に無い所は地理院の建物)。
   建物は PLATEAU と、PLATEAU に無い地理院の建物 (int_gsi_buildings、用途不明として扱う)。

   1. 世帯数: 町丁・字等の住宅の建て方別の主世帯数 (国勢調査) を、同じ町丁・字等の同じ建て方の建物に配る。
      一戸建 (detached) は 1 棟に同じ数ずつ、共同住宅は延床面積の比で配る。
      同じ建て方の建物が世帯に比べて少ないとき (一戸建は世帯数の 8 割に満たない棟数、共同住宅は 1 世帯 20 m² に
      満たない延床面積) は、似た建物も加えて延床面積の比で配る。似た建物は、共同住宅なら階数の区分が合う
      3 階以上の住宅、どの建て方でも用途不明の建物 (町丁・字等の建物の 2 割以上が用途不明のときだけ)。
      町丁・字等にその建て方の建物が無いときは、次の順で最初に見つかった建物に延床面積の比で配る。
        住宅の建物 (建て方を問わない) → 用途が不明の建物 → すべての建物
   2. 人口: 世帯数に、一戸建と共同住宅の 1 世帯あたり人員の重みを掛け、町丁・字等の人口に合わせて配る。
      重みは都道府県ごとに、主世帯の 9 割以上が一戸建 (共同住宅) の町丁・字等の人口 ÷ 主世帯数。
      町丁・字等の合計は国勢調査の人口に一致する。
      世帯の無い町丁・字等の人口 (施設の入所者など) は、その町丁・字等の建物に延床面積の比で配る。
   3. 250m メッシュ: 人口を 250m メッシュの人口 (国勢調査) と町丁・字等の人口の両方に近づくよう繰り返し合わせる。
      世帯数は人口と同じ倍率で動かし、町丁・字等の合計に合わせ直す。

   4. 年齢: 町丁・字等の男女・5 歳階級別人口 (国勢調査) を、建物の区分 (building_group) ごとに分ける (int_building_age_share)。
   5. 世帯の型: 町丁・字等の世帯人員別・家族類型別の一般世帯数を、同じく建物の区分ごとに分ける (int_building_household_share)。

   allocation は配り方: building_class (同じ建て方)、similar_buildings (同じ建て方と似た建物)、
   residential (住宅の建物)、unknown_usage (用途不明)、any_building (すべての建物)。1 棟に複数の配り方が重なったときは、先の順で最初のものを出す。 #}

SELECT
    year,
    gml_id,
    building_id,
    city_code,
    key_code,
    mesh_code,
    latitude,
    longitude,
    usage,
    source,
    building_class,
    storeys_above_ground,
    floor_area_m2,
    building_group,
    ROUND(p.households, 2) AS households,
    ROUND(p.population, 2) AS population,
    p.households AS households_exact,
    p.population AS population_exact,
    p.population * a.share_under_15 AS population_under_15,
    p.population * a.share_15_64 AS population_15_64,
    p.population * a.share_65_over AS population_65_over,
    p.population * a.share_75_over AS population_75_over,
    COALESCE(p.households * h.share_one_person, 0) AS households_one_person,
    COALESCE(p.households * h.share_with_65_over, 0) AS households_with_65_over,
    allocation
FROM {{ ref('int_building_population') }} AS p
INNER JOIN {{ ref('int_buildings') }} USING (gml_id, key_code)
LEFT JOIN (
    SELECT
        year,
        key_code,
        building_group,
        SUM(share) FILTER (WHERE band <= 2) AS share_under_15,
        SUM(share) FILTER (WHERE band BETWEEN 3 AND 12) AS share_15_64,
        SUM(share) FILTER (WHERE band >= 13) AS share_65_over,
        SUM(share) FILTER (WHERE band = 15) AS share_75_over
    FROM {{ ref('int_building_age_share') }}
    GROUP BY year, key_code, building_group
) AS a USING (year, key_code, building_group)
LEFT JOIN (
    SELECT
        year,
        key_code,
        building_group,
        SUM(share) FILTER (WHERE variable = 'household_size' AND category = '1') AS share_one_person,
        SUM(share) FILTER (WHERE variable = 'with_65_over' AND category = 'yes') AS share_with_65_over
    FROM {{ ref('int_building_household_share') }}
    GROUP BY year, key_code, building_group
) AS h USING (year, key_code, building_group)
