{# 町丁・字等別・世帯の年間収入階級別の世帯数。

   町丁・字等の一般世帯を国勢調査の住宅の所有の関係で3つに分け、それぞれに、
   住宅・土地統計調査の市区町村の同じ所有の関係の年収分布を掛けて足す。
     世帯数(町丁, 年収) = Σ_所有の関係 世帯数(町丁, 所有の関係) × 割合(市区町村, 所有の関係, 年収)
   同じ市区町村の中でも、持ち家の多い町丁は高め、民営借家の多い町丁は低めに出る。
   市区町村の中で所有の関係が同じなら、年収の分布も同じだと仮定する。

   分布の選び方は city_income_share、所有の関係別の世帯数の作り方は int_small_area_tenure_households。

   世帯数は住宅に住む一般世帯 (国勢調査 2020年)。年収は住宅・土地統計調査 (2023年) の分布。
   年をまたいで組み合わせている。

   秘匿の町丁・字等は cat02 = '3' の行で見分け、is_secret に出す。 #}
WITH area AS (
    SELECT
        key_code,
        ANY_VALUE(city_code) AS city_code,
        ANY_VALUE(prefecture) AS prefecture,
        ANY_VALUE(city_and_county) AS city_and_county,
        ANY_VALUE(area_name) AS area_name
    FROM {{ ref('stg_small_area') }}
    GROUP BY key_code
),

estimated AS (
    SELECT k.key_code, s.income_class_code, SUM(k.households * s.share) AS households
    FROM {{ ref('int_small_area_tenure_households') }} AS k
    INNER JOIN {{ ref('city_income_share') }} AS s USING (city_code, tenure_group)
    GROUP BY ALL
),

quality AS (
    SELECT
        k.key_code,
        SUM(k.households) AS general_households,
        SUM(k.households) FILTER (WHERE l.share_level IN ('municipality', 'ward')) / NULLIF(SUM(k.households), 0) AS local_share_ratio,
        SUM(k.households) FILTER (WHERE l.share_level = 'remainder') / NULLIF(SUM(k.households), 0) AS remainder_share_ratio
    FROM {{ ref('int_small_area_tenure_households') }} AS k
    LEFT JOIN (SELECT DISTINCT city_code, tenure_group, share_level FROM {{ ref('city_income_share') }}) AS l USING (city_code, tenure_group)
    GROUP BY k.key_code
),

secret AS (
    SELECT DISTINCT key_code FROM {{ ref('stg_small_area_tenure') }} WHERE cat02 = '3'
),

classes AS (
    SELECT DISTINCT income_class_code, income_class, income_lower, income_upper
    FROM {{ ref('stg_housing_survey') }}
)

SELECT
    a.key_code,
    a.city_code,
    a.prefecture,
    a.city_and_county,
    a.area_name,
    e.income_class_code,
    cl.income_class,
    cl.income_lower,
    cl.income_upper,
    ROUND(e.households, 1) AS households,
    e.households AS households_exact,
    ROUND(q.general_households, 1) AS general_households,
    a.key_code IN (SELECT key_code FROM secret) AS is_secret,
    ROUND(e.households / NULLIF(q.general_households, 0), 4) AS households_share,
    ROUND(CASE WHEN q.general_households > 0 THEN COALESCE(q.local_share_ratio, 0) END, 3) AS local_share_ratio,
    ROUND(CASE WHEN q.general_households > 0 THEN COALESCE(q.remainder_share_ratio, 0) END, 3) AS remainder_share_ratio
FROM estimated AS e
INNER JOIN area AS a ON e.key_code = a.key_code
INNER JOIN quality AS q ON e.key_code = q.key_code
INNER JOIN classes AS cl ON e.income_class_code = cl.income_class_code
ORDER BY a.key_code, e.income_class_code
