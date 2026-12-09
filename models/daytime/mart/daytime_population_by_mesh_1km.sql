{# 1kmメッシュ別の昼間人口。市区町村の公表値をメッシュへ按分して作る。
   e_stat の census.daytime_population_mesh_1km から移した推計で、手法は変えていない。

   ■ 考え方

   昼間人口は市区町村までしか公表されていない。公表値の内訳は次の恒等式を満たす。

     夜間人口 = A6101 + A6102 + A6103 + A6104 + 不詳
     昼間人口 = A6101 + A6102 + A6105 + A6106 + 不詳

     A6101 従業も通学もしていない人口   A6102 自市区町村で従業・通学している人口
     A6103 / A6104 流出人口(県内 / 他県)  A6105 / A6106 流入人口(県内 / 他県)

   不詳 (従業地・通学地が不明な常住者) は昼夜とも同じ値で、常住地に留まる扱いになる。
   そこで昼間人口を2つに割り、別のウェイトで配る。

     その場に残る人     = A6101 + 不詳           → 夜間人口で按分
     そこで働く・学ぶ人 = A6102 + A6105 + A6106  → 従業者数で按分

   ウェイトは市区町村内で正規化するので、市区町村ごとに合計すると公表昼間人口 (A6107) に
   一致する (tests/mesh_matches_municipal_totals.sql)。

   ■ 市区町村の割り当て

   メッシュ統計には市区町村コードが付かないので、メッシュの中心点を含む町丁・字等の
   市区町村を採る。境界をまたぐメッシュは中心点のある市区町村へ丸ごと入る。
   中心点がどの町丁・字等にも入らないメッシュ (離島・海上など) は昼間人口 = 夜間人口とする。

   ■ 限界

   - 従業者数は平成28年経済センサスで、流入の総量は令和2年の公表値。ずれるのは市区町村内の配分だけ
   - 従業者数は A～R 全産業 (S 公務を除く)。官公庁の集積は流入ウェイトに乗らない
   - 通学による流入は学校所在地別の在学者数が公的オープンデータに無いため、従業者数で代用する #}

WITH mesh AS (
    -- 事業所だけがあって人口0のメッシュ (工業地帯など) を落とさないよう FULL JOIN
    SELECT
        COALESCE(p.mesh_code, e.mesh_code) AS mesh_code,
        COALESCE(p.nighttime_population, 0) AS nighttime_population,
        COALESCE(e.employees, 0) AS employees,
        COALESCE(e.establishments, 0) AS establishments
    FROM {{ ref('stg_mesh_population') }} AS p
    FULL JOIN {{ ref('stg_mesh_employees') }} AS e ON p.mesh_code = e.mesh_code
),

centroid AS (
    -- 3次メッシュコード pp uu q v r w の南西端は 緯度 (p + (q + r/10)/8) / 1.5、
    -- 経度 100 + u + (v + w/10)/8。中心はそこから半区画ずらす
    SELECT
        mesh_code,
        ST_Point(
            100 + CAST(SUBSTR(mesh_code, 3, 2) AS INTEGER)
            + (CAST(SUBSTR(mesh_code, 6, 1) AS INTEGER) + CAST(SUBSTR(mesh_code, 8, 1) AS INTEGER) / 10.0 + 0.05) / 8.0,
            (
                CAST(SUBSTR(mesh_code, 1, 2) AS INTEGER)
                + (CAST(SUBSTR(mesh_code, 5, 1) AS INTEGER) + CAST(SUBSTR(mesh_code, 7, 1) AS INTEGER) / 10.0 + 0.05) / 8.0
            ) / 1.5
        ) AS point
    FROM mesh
),

assigned AS (
    -- 9桁(字)と11桁(丁目)は排他タイルなので、同じ点が複数に載っても市区町村は同じ
    SELECT c.mesh_code, MIN(s.city_code) AS city_code
    FROM centroid AS c
    INNER JOIN {{ ref('stg_small_area') }} AS s ON ST_Intersects(s.geometry, c.point)
    GROUP BY c.mesh_code
),

weighted AS (
    SELECT
        m.*,
        a.city_code,
        SUM(m.nighttime_population) OVER (PARTITION BY a.city_code) AS city_night_sum,
        SUM(m.employees) OVER (PARTITION BY a.city_code) AS city_employee_sum
    FROM mesh AS m
    LEFT JOIN assigned AS a ON m.mesh_code = a.mesh_code
),

estimated AS (
    SELECT
        w.mesh_code,
        w.city_code,
        w.nighttime_population,
        w.employees,
        w.establishments,
        CASE
            -- 市区町村が引けない、または公表値の内訳が無い場合は動かさない
            WHEN c.city_code IS NULL THEN w.nighttime_population
            ELSE
                COALESCE(c.staying * w.nighttime_population / NULLIF(w.city_night_sum, 0), 0)
                + CASE
                    -- 市区町村内に事業所が1つも無いときは夜間人口で配る (自宅従業などが残るため)
                    WHEN w.city_employee_sum > 0 THEN c.commuting_in * w.employees / w.city_employee_sum
                    ELSE COALESCE(c.commuting_in * w.nighttime_population / NULLIF(w.city_night_sum, 0), 0)
                END
        END AS daytime_population
    FROM weighted AS w
    LEFT JOIN {{ ref('municipal_daytime_control') }} AS c ON w.city_code = c.city_code
)

SELECT
    mesh_code,
    city_code,
    CAST(nighttime_population AS BIGINT) AS nighttime_population,
    CAST(ROUND(daytime_population) AS BIGINT) AS daytime_population,
    CASE
        WHEN nighttime_population > 0 THEN ROUND(daytime_population * 100.0 / nighttime_population, 1)
    END AS daytime_ratio,
    CAST(ROUND(daytime_population) AS BIGINT) - CAST(nighttime_population AS BIGINT) AS daytime_night_diff,
    CAST(employees AS BIGINT) AS employees,
    CAST(establishments AS BIGINT) AS establishments,
    -- メッシュ単位で丸めると市区町村の合計が丸めの分だけずれるので、丸める前の値も持つ
    daytime_population AS daytime_population_exact,
    m.geometry
FROM estimated
LEFT JOIN {{ ref('stg_mesh_1km') }} AS m USING (mesh_code)
ORDER BY mesh_code
