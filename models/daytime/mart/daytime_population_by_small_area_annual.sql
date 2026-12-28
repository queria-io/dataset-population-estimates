{# 町丁・字等別の各年1月1日の昼間人口。作り方は small_area_daytime_annual。 #}
SELECT
    * EXCLUDE (nighttime_population, staying, gathering),
    ROUND(nighttime_population, 1) AS nighttime_population,
    ROUND(staying + gathering, 1) AS daytime_population
FROM {{ ref('small_area_daytime_annual') }}
ORDER BY key_code, year
