{# 250m メッシュ別の各年1月1日の人口。町丁・字等の各年の推計 (population_by_small_area) を、町丁の中の建物ごとの推計人口
   (buildings.population_by_building、2020 年) の割合でメッシュに配る。

   1. 町丁・字等 × メッシュごとに、建物の人口を年齢 3 区分と 75 歳以上に分けて足し、町丁・字等の合計に対する割合を出す。
      ある年齢の人が建物の推計に 1 人もいない町丁・字等は、総数の割合を使う。
   2. 町丁・字等のその年の年齢別の人口に 1 の割合を掛け、メッシュごとに足す。総数は年齢 3 区分の合計で、小数第1位に丸める。丸めて 0 人になるメッシュは行を作らない。
   3. 推計人口のある建物が無い町丁・字等 (104 か所、約 2.3 万人) は、町丁・字等の中の 1 点 (ST_PointOnSurface) のメッシュに全員を置く。

   町丁の中の人の分布は 2020 年のまま変わらないとみなす。町丁・字等の人口はメッシュの合計で変わらない。
   1 つの年のメッシュの行だけを Range で読めるよう、年 × 1 次メッシュごとのファイルに分け、mesh_code の順に書く (dbt_project.yml)。 #}
WITH building AS (
    SELECT
        key_code, mesh_code,
        SUM(population_exact) AS total,
        SUM(population_under_15) AS under_15,
        SUM(population_15_64) AS from_15_to_64,
        SUM(population_65_over) AS over_65,
        SUM(population_75_over) AS over_75
    FROM {{ ref('buildings_population_by_building') }}
    WHERE year = {{ var('buildings_reference_year') }}
      AND population_exact > 0
    GROUP BY ALL
),

share AS (
    SELECT
        key_code, mesh_code,
        COALESCE(under_15 / NULLIF(SUM(under_15) OVER area, 0), total / SUM(total) OVER area) AS under_15,
        COALESCE(from_15_to_64 / NULLIF(SUM(from_15_to_64) OVER area, 0), total / SUM(total) OVER area) AS from_15_to_64,
        COALESCE(over_65 / NULLIF(SUM(over_65) OVER area, 0), total / SUM(total) OVER area) AS over_65,
        COALESCE(over_75 / NULLIF(SUM(over_75) OVER area, 0), total / SUM(total) OVER area) AS over_75
    FROM building
    WINDOW area AS (PARTITION BY key_code)
    UNION ALL
    -- 境界は 1 つの町丁・字等が複数の多角形に分かれるので、人口の一番多い多角形の点を使う
    SELECT key_code, {{ mesh_250m_code('ST_Y(point)', 'ST_X(point)') }} AS mesh_code, 1, 1, 1, 1
    FROM (
        SELECT key_code, ARG_MAX(ST_PointOnSurface(geometry), COALESCE(population, 0)) AS point
        FROM {{ ref('stg_small_area') }}
        WHERE key_code NOT IN (SELECT key_code FROM building)
        GROUP BY key_code
    )
),

-- 年齢別の人口は小数第1位に丸めてあるので、合計が population_exact になるようにそろえる
small_area AS (
    SELECT
        key_code, year, reference_date, population_under_15, population_15_64, population_65_over, population_75_over,
        population_exact / NULLIF(population_under_15 + population_15_64 + population_65_over, 0) AS scale
    FROM {{ ref('current_population_population_by_small_area') }}
    WHERE population_exact > 0
),

mesh AS (
    SELECT
        s.mesh_code, a.year, a.reference_date,
        SUM(a.scale * a.population_under_15 * s.under_15) AS under_15,
        SUM(a.scale * a.population_15_64 * s.from_15_to_64) AS from_15_to_64,
        SUM(a.scale * a.population_65_over * s.over_65) AS over_65,
        SUM(a.scale * a.population_75_over * s.over_75) AS over_75
    FROM small_area AS a
    INNER JOIN share AS s ON s.key_code = a.key_code
    GROUP BY ALL
)

SELECT
    mesh_code,
    SUBSTR(mesh_code, 1, 4) AS mesh_80km_code,
    year,
    reference_date,
    ROUND(under_15 + from_15_to_64 + over_65, 1) AS population,
    ROUND(under_15, 1) AS population_under_15,
    ROUND(from_15_to_64, 1) AS population_15_64,
    ROUND(over_65, 1) AS population_65_over,
    ROUND(LEAST(over_75, over_65), 1) AS population_75_over
FROM mesh
WHERE under_15 + from_15_to_64 + over_65 >= 0.05
ORDER BY year, mesh_code
