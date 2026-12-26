{# 2015年の町丁・字等の人口を、2020年の町丁・字等に配る割合 (share、2015年の町丁・字等ごとに足すと 1)。
   重なる面積 × 2020年の人口密度に比例させる。2020年に人が住まない所だけに重なるときは面積の比で配る。
   どちらの町丁・字等から見ても 3% 以下の重なりは、境界線を描き直したずれとして除く (いちばん大きい重なりは残す)。 #}
WITH overlapping AS (
    SELECT o.*, b.population, b.population * o.overlap_area / o.area_2020 AS residents
    FROM {{ ref('int_small_area_overlap_2015') }} AS o
    INNER JOIN {{ ref('stg_small_area_2020') }} AS b ON b.key_code = o.key_code
    -- 都道府県の境の線は、2 つの県で描き方が違うので、同じ都道府県の中だけで配る
    WHERE LEFT(o.key_code, 2) = LEFT(o.key_code_2015, 2)
    QUALIFY o.overlap_area > 0.03 * LEAST(o.area_2015, o.area_2020)
         OR ROW_NUMBER() OVER (PARTITION BY o.key_code_2015 ORDER BY o.overlap_area DESC, o.key_code) = 1
)

SELECT
    key_code_2015,
    key_code,
    CASE
        WHEN SUM(residents) OVER same_area > 0 THEN residents / SUM(residents) OVER same_area
        ELSE overlap_area / SUM(overlap_area) OVER same_area
    END AS share,
    overlap_area / GREATEST(area_2015, area_2020) AS boundary_match
FROM overlapping
WINDOW same_area AS (PARTITION BY key_code_2015)
