{# 介護保険施設の位置と定員 (介護サービス情報公表システム、mhlw)。
   定員が 0 か非公表の施設は、同じ種類の施設の全国の中央値を使う。 #}
WITH facility AS (
    SELECT service_type, longitude, latitude, CASE WHEN capacity BETWEEN 1 AND 999 THEN capacity END AS capacity
    FROM mhlw.long_term_care.establishments
    WHERE service_type IN ('介護老人福祉施設', '地域密着型介護老人福祉施設入所者生活介護', '介護老人保健施設', '介護医療院')
)

SELECT longitude, latitude, COALESCE(capacity, MEDIAN(capacity) OVER (PARTITION BY service_type)) AS capacity
FROM facility
QUALIFY latitude IS NOT NULL
