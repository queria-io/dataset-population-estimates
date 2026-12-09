{# daytime.population_by_small_area を市区町村ごとに合計すると公表昼間人口 (A6107) に一致すること。
   ウェイトは市区町村の中で正規化しているので、按分の分母を取り違える・割り当てが重なる
   といった壊れ方をしない限り、丸める前の値は浮動小数の誤差の範囲で一致する。 #}
WITH estimated AS (
    SELECT city_code, SUM(daytime_population_exact) AS estimated
    FROM {{ ref('daytime_population_by_small_area') }}
    WHERE city_code IS NOT NULL
    GROUP BY city_code
)

SELECT e.city_code, e.estimated, c.daytime_official
FROM estimated AS e
INNER JOIN {{ ref('municipal_daytime_control') }} AS c ON e.city_code = c.city_code
WHERE ABS(e.estimated - c.daytime_official) > 1
