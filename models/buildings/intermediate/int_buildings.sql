{# 推計に使う建物。PLATEAU の建物と、PLATEAU に無い地理院の建物 (用途不明として扱う)。
   建物の代表点の 250m メッシュコードと、年齢の構成を分ける建物の区分 (building_group) を付ける。
   building_group: 一戸建は建築年で detached_new (2005 年以降)・detached_old (1980 年以前)・detached (それ以外と不明)、
   共同住宅は apartment_1_2 (1〜2 階) と apartment_3_over (3 階以上)、ほかは other。
   PLATEAU と地理院の建物を読む重い処理を一度で済ませるため、hidden のテーブルに残す。 #}

SELECT
    *,
    {{ mesh_250m_code('latitude', 'longitude') }} AS mesh_code,
    CASE
        WHEN building_class = 'detached' AND year_of_construction >= 2005 THEN 'detached_new'
        WHEN building_class = 'detached' AND year_of_construction <= 1980 THEN 'detached_old'
        WHEN building_class = 'detached' THEN 'detached'
        WHEN building_class = 'apartment_1_2' THEN 'apartment_1_2'
        WHEN building_class LIKE 'apartment%' THEN 'apartment_3_over'
        ELSE 'other'
    END AS building_group
FROM (
    SELECT * FROM {{ ref('stg_plateau_buildings') }}
    UNION ALL BY NAME
    SELECT * FROM {{ ref('stg_gsi_buildings') }}
)
