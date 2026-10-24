{# 地域・所有の関係ごとに、年収階級の割合を足すと 1 になること。 #}
SELECT area, area_level, tenure_group, SUM(share) AS share_sum
FROM {{ ref('income_share') }}
WHERE group_households > 0
GROUP BY ALL
HAVING ABS(SUM(share) - 1) > 1e-9
