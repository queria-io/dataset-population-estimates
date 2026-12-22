{# 推計に使う建物。PLATEAU の建物と、PLATEAU に無い地理院の建物 (用途不明として扱う)。
   建物の代表点の 250m メッシュコードを付ける。
   PLATEAU と地理院の建物を読む重い処理を一度で済ませるため、hidden のテーブルに残す。 #}

SELECT
    *,
    {{ mesh_250m_code('latitude', 'longitude') }} AS mesh_code
FROM (
    SELECT * FROM {{ ref('stg_plateau_buildings') }}
    UNION ALL BY NAME
    SELECT * FROM {{ ref('stg_gsi_buildings') }}
)
