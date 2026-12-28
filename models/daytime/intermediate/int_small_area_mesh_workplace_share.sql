{# 町丁・字等で働く・学ぶ人を 250m メッシュに分ける割合。

   1. 町丁・字等の従業者数を、建物の床面積の割合でメッシュに分ける。数えるのは住宅以外の用途、店舗などとの併用住宅、
      用途の分からない PLATEAU の建物。用途の無い地理院の建物は、住宅らしさ (residential_weight) を引いた分を数える。
      数える建物が無い町丁・字等は全部の建物、建物が 1 つも無い町丁・字等は中の 1 点のメッシュを使う。
   2. メッシュの値の 1km ごとの合計を 1km メッシュの従業者数 (平成28年経済センサス) に近づけ (1 回に 1/4〜4 倍まで)、
      町丁・字等の合計に合わせ直す。これを 3 回繰り返す。 #}
WITH building AS (
    SELECT
        key_code,
        mesh_code,
        SUM(CASE
            WHEN source = 'gsi' THEN floor_area_m2 * (1 - residential_weight)
            WHEN usage IN ('住宅', '共同住宅') THEN 0
            ELSE floor_area_m2
        END) AS workplace_area,
        SUM(floor_area_m2) AS floor_area
    FROM {{ ref('int_buildings') }}
    WHERE key_code IS NOT NULL AND floor_area_m2 > 0
    GROUP BY ALL
),

cell AS (
    -- 住宅だけの町丁・字等でも割合が決まるよう、全部の床面積をごく小さい重みで足す
    SELECT key_code, mesh_code, workplace_area + floor_area * 1e-6 AS weight FROM building
    UNION ALL
    SELECT key_code, {{ mesh_250m_code('ST_Y(point)', 'ST_X(point)') }}, 1
    FROM (
        SELECT key_code, ARG_MAX(ST_PointOnSurface(geometry), COALESCE(population, 0)) AS point
        FROM {{ ref('stg_small_area') }}
        WHERE key_code NOT IN (SELECT key_code FROM building)
        GROUP BY key_code
    )
),

step_0 AS MATERIALIZED (
    SELECT
        c.key_code,
        c.mesh_code,
        LEFT(c.mesh_code, 8) AS mesh_1km_code,
        COALESCE(t.employees, 0) + 0.001 AS town_employees,
        COALESCE(m.employees, 0) AS mesh_employees,
        (COALESCE(t.employees, 0) + 0.001) * c.weight / SUM(c.weight) OVER (PARTITION BY c.key_code) AS employees
    FROM cell AS c
    LEFT JOIN {{ ref('int_small_area_employees') }} AS t ON t.key_code = c.key_code AND t.industry_code = 'AS'
    LEFT JOIN {{ ref('stg_mesh_employees') }} AS m ON m.mesh_code = LEFT(c.mesh_code, 8)
),
{% for i in range(1, 4) %}
mesh_{{ i }} AS (
    SELECT
        * EXCLUDE (employees),
        employees * LEAST(GREATEST(mesh_employees / SUM(employees) OVER (PARTITION BY mesh_1km_code), 0.25), 4) AS employees
    FROM step_{{ i - 1 }}
),

step_{{ i }} AS MATERIALIZED (
    SELECT * EXCLUDE (employees), town_employees * employees / SUM(employees) OVER (PARTITION BY key_code) AS employees
    FROM mesh_{{ i }}
){{ ',' if not loop.last }}
{% endfor %}
SELECT key_code, mesh_code, employees / town_employees AS share
FROM step_3
