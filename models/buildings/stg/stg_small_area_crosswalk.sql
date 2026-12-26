{# 国勢調査の年 (year) の町丁・字等 (area_code) を、令和2年の境界 (e_stat の boundary.small_area_boundaries) の
   町丁・字等 (key_code) に対応づける。令和2年は同じコードどうし。
   令和7年の境界データはまだ無いので、建物は令和2年の境界で町丁・字等に置き、令和7年の値をこの表で移す。

   令和7年の町丁・字等 (丁目などに分かれていればその丁目) ごとに、移す先と割合 (share、足すと 1) を持つ。
   次の順に決め、前の段で決まった町丁・字等は後の段に使わない。
   1. code: 同じコードの町丁・字等がある
   2. small_area: 同じ 9 桁 (町丁・字等) の中の、1 で対応の付かなかった令和2年の町丁・字等へ
   3. city: 同じ市区町村の中の、対応の付かなかった令和2年の町丁・字等へ
   4. prefecture: 同じ都道府県の中の、対応の付かなかった令和2年の町丁・字等へ (区の再編でコードが変わった市)
   2〜4 は、対応の付かなかった令和7年の町丁・字等をまとめ、令和2年の人口の比で割る。 #}
WITH r7_all AS (
    SELECT area_code, area_level, population
    FROM e_stat.census.population_and_households_by_small_area_2025
    WHERE area_level IN ('small_area', 'small_area_detail')
),

r7 AS (
    SELECT area_code, population
    FROM r7_all AS a
    WHERE area_level = 'small_area_detail'
       OR NOT EXISTS (
           SELECT 1 FROM r7_all AS d
           WHERE d.area_level = 'small_area_detail' AND LEFT(d.area_code, 9) = a.area_code
       )
),

r2 AS (
    SELECT key_code, population
    FROM e_stat.boundary.small_area_boundaries
    WHERE LENGTH(key_code) IN (9, 11)
),

exact AS (
    SELECT r7.area_code, r7.area_code AS key_code, 1.0 AS share, 'code' AS method
    FROM r7
    INNER JOIN r2 ON r7.area_code = r2.key_code
),

r7_rest AS (
    SELECT area_code FROM r7 WHERE area_code NOT IN (SELECT area_code FROM exact)
),

r2_rest AS (
    SELECT key_code, population FROM r2 WHERE key_code NOT IN (SELECT key_code FROM exact)
),

{% for level, width in [('small_area', 9), ('city', 5), ('prefecture', 2)] %}
pool_{{ level }} AS (
    SELECT
        r7.area_code,
        r2.key_code,
        COALESCE(
            r2.population / NULLIF(SUM(r2.population) OVER (PARTITION BY r7.area_code), 0),
            1.0 / COUNT(*) OVER (PARTITION BY r7.area_code)
        ) AS share,
        '{{ level }}' AS method
    FROM r7_rest AS r7
    INNER JOIN r2_rest AS r2 ON LEFT(r7.area_code, {{ width }}) = LEFT(r2.key_code, {{ width }})
    {% if not loop.first %}
    WHERE r7.area_code NOT IN (
        {% for prev in ['small_area', 'city', 'prefecture'][:loop.index0] %}
        SELECT area_code FROM pool_{{ prev }}{% if not loop.last %} UNION ALL{% endif %}
        {% endfor %}
    )
      AND r2.key_code NOT IN (
        {% for prev in ['small_area', 'city', 'prefecture'][:loop.index0] %}
        SELECT key_code FROM pool_{{ prev }}{% if not loop.last %} UNION ALL{% endif %}
        {% endfor %}
    )
    {% endif %}
){% if not loop.last %},{% endif %}
{% endfor %}

SELECT 2020 AS year, key_code AS area_code, key_code, 1.0 AS share, 'code' AS method FROM r2
UNION ALL
SELECT 2025 AS year, * FROM (
    SELECT * FROM exact
    UNION ALL SELECT * FROM pool_small_area
    UNION ALL SELECT * FROM pool_city
    UNION ALL SELECT * FROM pool_prefecture
)
