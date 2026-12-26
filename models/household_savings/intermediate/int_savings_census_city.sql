{# 国勢調査の市区町村コード (政令指定都市は区) を、推計の市区町村コード (政令指定都市は市) に対応づける。
   国勢調査は政令指定都市を区で持つので、市の名前で市にまとめる。 #}
WITH city AS (
    SELECT city_code, city_and_county FROM {{ ref('stg_city_taxable_income') }}
)

SELECT h.area_code, c.city_code, h.general_households, h.one_person_households
FROM {{ ref('stg_city_household_size') }} AS h
INNER JOIN city AS c
    ON h.area_code = c.city_code
    OR (
        h.area_code NOT IN (SELECT city_code FROM city)
        AND LEFT(h.area_code, 2) = LEFT(c.city_code, 2)
        AND starts_with(h.area_name, c.city_and_county)
    )
