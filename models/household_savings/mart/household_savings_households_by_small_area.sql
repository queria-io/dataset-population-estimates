{# 町丁・字等別・世帯の貯蓄現在高の 3 区分別の世帯数。

   1. 町丁・字等の住宅の所有の関係 (持ち家・民営借家・公的な借家・給与住宅) の構成比に、
      全国の所有の関係別の 3 区分の割合を掛けて足し、一般世帯数を掛ける。
      4 つのどれにも世帯が無い町丁・字等は、市区町村の構成比を使う
   2. 市区町村ごとに、3 区分の合計が household_savings.households_by_city に、町丁・字等の合計が一般世帯数に
      一致するまで、比例で交互に合わせる (反復比例調整)

   同じ市区町村の中の差は、所有の関係の差だけから出る。町丁・字等のコードは令和7年国勢調査のもの。 #}
{% set tenures = ['owned', 'private_rented', 'public_rented', 'company_housing'] %}
{% set iterations = 10 %}

WITH counts AS (
    SELECT c.city_code, t.*
    FROM {{ ref('stg_small_area_tenure_2025') }} AS t
    INNER JOIN {{ ref('int_savings_census_city') }} AS c ON LEFT(t.area_code, 5) = c.area_code
),

composition AS (
    SELECT
        city_code,
        area_code,
        area_name,
        is_secret,
        general_households,
        {%- for t in tenures %}
        COALESCE(
            {{ t }} / NULLIF({{ tenures | join(' + ') }}, 0),
            SUM({{ t }}) OVER city / SUM({{ tenures | join(' + ') }}) OVER city
        ) AS {{ t }}{{ ',' if not loop.last }}
        {%- endfor %}
    FROM counts
    WINDOW city AS (PARTITION BY city_code)
),

fit_0 AS MATERIALIZED (
    SELECT
        t.city_code,
        t.area_code,
        t.general_households,
        s.savings_class_code,
        SUM(t.general_households * t.share * s.share) AS value
    FROM (UNPIVOT composition ON {{ tenures | join(', ') }} INTO NAME tenure_group VALUE share) AS t
    INNER JOIN {{ ref('int_savings_share_by_tenure') }} AS s USING (tenure_group)
    GROUP BY ALL
),
{% for i in range(iterations) %}
fit_{{ i }}_class AS MATERIALIZED (
    SELECT f.* REPLACE (
        f.value * m.households_exact
            / SUM(f.value) OVER (PARTITION BY f.city_code, f.savings_class_code) AS value
    )
    FROM fit_{{ i }} AS f
    INNER JOIN {{ ref('household_savings_households_by_city') }} AS m USING (city_code, savings_class_code)
),

fit_{{ i + 1 }} AS MATERIALIZED (
    SELECT * REPLACE (
        COALESCE(value * general_households / NULLIF(SUM(value) OVER (PARTITION BY area_code), 0), 0) AS value
    )
    FROM fit_{{ i }}_class
){{ ',' if not loop.last }}
{% endfor %}

SELECT
    f.area_code,
    f.city_code,
    m.prefecture,
    m.city_and_county,
    c.area_name,
    f.savings_class_code,
    m.savings_class,
    m.savings_lower,
    m.savings_upper,
    ROUND(f.value, 1) AS households,
    f.value AS households_exact,
    f.general_households::BIGINT AS general_households,
    c.is_secret,
    ROUND(f.value / NULLIF(f.general_households, 0), 4) AS households_share,
    ROUND(m.households_exact / m.general_households, 4) AS city_households_share,
    CASE WHEN f.general_households > 0 THEN ROUND(c.owned, 4) END AS owned_share
FROM fit_{{ iterations }} AS f
INNER JOIN composition AS c USING (area_code)
INNER JOIN {{ ref('household_savings_households_by_city') }} AS m
    ON f.city_code = m.city_code AND f.savings_class_code = m.savings_class_code
ORDER BY f.area_code, f.savings_class_code
