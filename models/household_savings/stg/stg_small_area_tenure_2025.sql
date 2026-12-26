{# 町丁・字等の住宅の所有の関係別の一般世帯数 (令和7年国勢調査)。area_code は令和7年の町丁・字等のコード。e_stat から読む。

   丁目などに分かれている字は丁目の行だけを使う。丁目が全部秘匿か 0 で、字にだけ値があるときは字の行を使う。
   秘匿の値は 0 にする (世帯は合算先の町丁・字等に入っている)。
   間借り・住宅以外・住居の種類不詳の世帯は、general_households にだけ入る。 #}
WITH census AS (
    SELECT
        area_code,
        area_level,
        ANY_VALUE(area_name) AS area_name,
        BOOL_OR(cat02 = '3') AS is_secret,
        COALESCE(MAX(value) FILTER (WHERE tenure = '一般世帯総数'), 0) AS general_households,
        COALESCE(MAX(value) FILTER (WHERE tenure = '持ち家'), 0) AS owned,
        COALESCE(MAX(value) FILTER (WHERE tenure = '民営借家'), 0) AS private_rented,
        COALESCE(MAX(value) FILTER (WHERE tenure = '公営・都市再生機構・公社の借家'), 0) AS public_rented,
        COALESCE(MAX(value) FILTER (WHERE tenure = '給与住宅'), 0) AS company_housing
    FROM e_stat.census.households_by_tenure_and_small_area_2025
    WHERE area_level IN ('small_area', 'small_area_detail')
    GROUP BY area_code, area_level
),

parent AS (
    SELECT LEFT(area_code, 9) AS area_code, SUM(general_households) > 0 AS use_details
    FROM census
    WHERE area_level = 'small_area_detail'
    GROUP BY 1
)

SELECT a.* EXCLUDE (area_level)
FROM census AS a
LEFT JOIN parent AS p ON LEFT(a.area_code, 9) = p.area_code
WHERE (a.area_level = 'small_area_detail') = COALESCE(p.use_details, FALSE)
