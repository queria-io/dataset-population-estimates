{# 市町村と東京都の特別区ごとの、納税義務者 1 人あたりの課税対象所得 (2022年度)、65歳以上の割合 (2020年国勢調査)、人口の重心。
   政令指定都市は市。特別区全体 (13100) は 23 区を足した行で、家計調査の都市として使う。 #}
WITH item AS (
    SELECT area_code, item_code, value
    FROM e_stat.social_demographic_statistics.economic_base_by_city_annual
    WHERE item_code IN ('C120110', 'C120120') AND year = 2022
    UNION ALL
    SELECT area_code, item_code, value
    FROM e_stat.social_demographic_statistics.population_and_households_by_city_annual
    WHERE item_code IN ('A1101', 'A1303') AND year = 2020
),

city AS (
    SELECT
        area_code AS city_code,
        SUM(value) FILTER (WHERE item_code = 'C120110') AS taxable_income,
        SUM(value) FILTER (WHERE item_code = 'C120120') AS taxpayers,
        SUM(value) FILTER (WHERE item_code = 'A1101') AS population,
        SUM(value) FILTER (WHERE item_code = 'A1303') AS population_65_and_over
    FROM item
    WHERE area_code <> '13100'
    GROUP BY area_code
),

-- 町丁・字等の人口で重み付けした市区町村の中心。政令指定都市は区をまとめる
point AS (
    SELECT
        COALESCE(w.parent_area, s.city_code) AS city_code,
        SUM(s.population) AS weight,
        SUM(ST_X(ST_Centroid(s.geometry)) * s.population) AS x,
        SUM(ST_Y(ST_Centroid(s.geometry)) * s.population) AS y
    FROM {{ ref('stg_small_area') }} AS s
    LEFT JOIN (
        SELECT DISTINCT area_code, parent_area
        FROM e_stat.census.employed_persons_by_occupation_and_city
        WHERE area_level = 'ward' AND parent_area <> '13100'
    ) AS w ON w.area_code = s.city_code
    GROUP BY 1
),

joined AS (
    SELECT * FROM city INNER JOIN point USING (city_code) WHERE population > 0 AND taxpayers > 0 AND weight > 0
    UNION ALL
    SELECT '13100', SUM(taxable_income), SUM(taxpayers), SUM(population), SUM(population_65_and_over), SUM(weight), SUM(x), SUM(y)
    FROM city INNER JOIN point USING (city_code)
    WHERE city_code LIKE '131%'
)

SELECT
    city_code,
    population,
    LN(taxable_income / taxpayers) AS log_income,
    population_65_and_over / population AS share_65_and_over,
    x / weight AS longitude,
    y / weight AS latitude
FROM joined
