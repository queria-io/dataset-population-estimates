-- 公開の合計 (町丁・字等・250m メッシュ) の中で、人数を隠した建物が 1 棟だけの組が無いこと。
-- 人口のある建物が 1 棟だけの組は、合計がその建物の値なので数えない
WITH b AS (
    SELECT e.year, e.key_code, e.mesh_code, s.gml_id IS NOT NULL AS suppressed, e.population_exact > 0 AS populated
    FROM {{ ref('int_building_estimate') }} AS e
    LEFT JOIN {{ ref('int_building_suppression') }} AS s USING (year, gml_id)
),
{%- for g in ['key_code', 'mesh_code'] %}
by_{{ g }} AS (
    SELECT '{{ g }}' AS grouping, year, {{ g }} AS code
    FROM b
    GROUP BY year, {{ g }}
    HAVING COUNT(*) FILTER (WHERE suppressed) = 1 AND COUNT(*) FILTER (WHERE populated) > 1
){{ ',' if not loop.last }}
{%- endfor %}
SELECT * FROM by_key_code
UNION ALL
SELECT * FROM by_mesh_code
