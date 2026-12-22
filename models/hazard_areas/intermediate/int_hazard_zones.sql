{# 災害の想定区域のポリゴンを、点と突き合わせやすい小片にしたもの。
   区域には頂点が数万ある大きなポリゴンがあり、点の内外の判定がそのたびに重くなる。
   頂点が 256 を超えるポリゴンは ST_Subdivide で 256 頂点以下の小片に分ける (覆う範囲は変わらない)。
   GeometryCollection (津波・土砂に少しある) はポリゴンだけを取り出す。
   xmin〜ymax は小片の外接矩形。 #}

WITH zones AS (
    SELECT
        hazard_type,
        class_rank,
        CASE
            WHEN ST_GeometryType(geometry)::VARCHAR = 'GEOMETRYCOLLECTION' THEN ST_CollectionExtract(geometry, 3)
            ELSE geometry
        END AS geometry
    FROM {{ ref('stg_hazard_zones') }}
),

pieces AS (
    SELECT
        hazard_type,
        class_rank,
        UNNEST(
            CASE
                WHEN ST_NPoints(geometry) > 256 THEN ST_Dump(ST_Subdivide(geometry, 256))
                ELSE [{'geom': geometry, 'path': []}]
            END
        ).geom AS geometry
    FROM zones
)

SELECT
    hazard_type,
    class_rank,
    geometry,
    ST_XMin(geometry) AS xmin,
    ST_YMin(geometry) AS ymin,
    ST_XMax(geometry) AS xmax,
    ST_YMax(geometry) AS ymax
FROM pieces
