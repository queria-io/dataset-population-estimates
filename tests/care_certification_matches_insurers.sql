{# 町丁・字等の認定者数を保険者ごとに合計すると、公表された認定者数を上回らない (丸めの差まで)。
   秘匿された町丁・字等の分だけ少なくなるので、全国では公表値の 99% 以上になる。 #}
WITH estimated AS (
    SELECT i.insurer, SUM(e.certified_persons) AS estimated, COUNT(*) AS areas
    FROM {{ ref('care_certification_certified_persons_by_small_area') }} AS e
    INNER JOIN {{ ref('stg_care_certification_insurer') }} AS i USING (city_code)
    GROUP BY i.insurer
),

published AS (
    SELECT insurer, SUM(certified) AS certified FROM {{ ref('stg_care_certification_certified') }} GROUP BY insurer
)

SELECT insurer, certified, estimated
FROM published
LEFT JOIN estimated USING (insurer)
WHERE estimated IS NULL OR estimated > certified + 0.05 * areas
UNION ALL
SELECT '全国', SUM(certified), SUM(estimated)
FROM published
LEFT JOIN estimated USING (insurer)
HAVING SUM(estimated) < 0.99 * SUM(certified)
