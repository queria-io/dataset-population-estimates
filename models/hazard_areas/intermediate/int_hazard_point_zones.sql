{# 建物 × 区域の種類ごとに、建物の代表点が入る区域の最も大きい区分の順位。どの区域にも入らない建物は行が無い。

   全国の区域 (int_hazard_zones の小片) と建物 (int_hazard_points) を直接重ねると重いので、
   緯度 7.5 秒 × 経度 11.25 秒 (3 次メッシュの 1/4) の升目の番号で先に結び、外接矩形に入る組だけ ST_Intersects で確かめる。
   区域は外接矩形が掛かるすべての升目に入れる。

   結合の表 (ハッシュ表) は建物の側にする。区域の側にするとポリゴンを全部メモリに載せて 12GB を超える。
   DuckDB は件数の見積もりで表の側を入れ替えるので、このモデルの間だけ build_side_probe_side の最適化を止め、
   書いた順 (右が建物) のままにする。 #}

{{ config(
    pre_hook="SET disabled_optimizers = 'build_side_probe_side'",
    post_hook="RESET disabled_optimizers",
) }}

WITH zone_rows AS (
    SELECT
        hazard_type,
        class_rank,
        geometry,
        xmin,
        ymin,
        xmax,
        ymax,
        UNNEST(range(FLOOR(ymin * 480)::INT, FLOOR(ymax * 480)::INT + 1)) AS cell_y
    FROM {{ ref('int_hazard_zones') }}
),

zone_cells AS (
    SELECT
        *,
        UNNEST(range(FLOOR(xmin * 320)::INT, FLOOR(xmax * 320)::INT + 1)) AS cell_x
    FROM zone_rows
)

SELECT
    p.gml_id,
    z.hazard_type,
    MAX(z.class_rank) AS class_rank
FROM zone_cells AS z
INNER JOIN {{ ref('int_hazard_points') }} AS p ON z.cell_y = p.cell_y AND z.cell_x = p.cell_x
-- 外接矩形で先に落とす。CASE にしないと、DuckDB が ST_Intersects を先に評価して遅い
WHERE
    CASE
        WHEN p.longitude BETWEEN z.xmin AND z.xmax AND p.latitude BETWEEN z.ymin AND z.ymax
            THEN ST_Intersects(z.geometry, ST_Point(p.longitude, p.latitude))
        ELSE FALSE
    END
GROUP BY p.gml_id, z.hazard_type
