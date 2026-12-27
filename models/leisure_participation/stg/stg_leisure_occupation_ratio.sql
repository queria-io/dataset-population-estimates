{# 男女 × 職業大分類 × 行動の種類ごとの、有業者全体に対する行動者率の比 (全国、令和3年社会生活基本調査)。e_stat から読む。
   職業の符号は国勢調査の A〜L にそろえる。分類不能の職業は有業者全体と同じ (1) とする。 #}
WITH rate AS (
    SELECT
        sex_code,
        CASE occupation_code
            WHEN '0' THEN 'L' WHEN '1' THEN 'G' WHEN '201' THEN 'A' WHEN '202' THEN 'B' WHEN '203' THEN 'C' WHEN '204' THEN 'D'
            WHEN '205' THEN 'E' WHEN '206' THEN 'F' WHEN '207' THEN 'H' WHEN '208' THEN 'I' WHEN '209' THEN 'J' WHEN '210' THEN 'K'
        END AS occupation_code,
        activity_group,
        activity_code,
        COALESCE(participation_rate, 0) AS rate
    FROM e_stat.time_use.leisure_participation_by_occupation_and_prefecture
    WHERE area_code = '00000' AND sex_code IN ('1', '2') AND occupation_code <> '2'
)

SELECT *, COALESCE(rate / NULLIF(MAX(rate) FILTER (WHERE occupation_code = 'L') OVER (PARTITION BY sex_code, activity_group, activity_code), 0), 1) AS ratio
FROM rate
