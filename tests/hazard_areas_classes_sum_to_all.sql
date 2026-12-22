{# hazard_areas の町丁・字等の表で、区分を足すと all に一致し、all は町丁・字等の地点の人口を超えない。 #}
WITH t AS (
    SELECT
        key_code,
        hazard_type,
        method,
        SUM(population) FILTER (WHERE class <> 'all') AS classes,
        SUM(population) FILTER (WHERE class = 'all') AS total,
        MAX(population_share) FILTER (WHERE class = 'all') AS share
    FROM {{ ref('hazard_areas_population_by_small_area') }}
    GROUP BY ALL
)
SELECT *
FROM t
WHERE ABS(classes - total) > 0.01 * GREATEST(total, 1) + 0.1
   OR share > 1.0001
