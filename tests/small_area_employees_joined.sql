{# 町丁・字等別の従業者数の全国の合計が、経済センサスの町丁・大字別の合計と 0.1% まで一致する (名前の照合で行が抜けたり重なったりしていない)。 #}
WITH total AS (
    SELECT
        (SELECT SUM(employees) FROM {{ ref('int_small_area_employees') }} WHERE industry_code = 'AS') AS estimated,
        (SELECT SUM(employees) FROM {{ ref('stg_town_employees') }} WHERE industry_code = 'AS') AS published
)

SELECT * FROM total WHERE estimated IS NULL OR ABS(estimated - published) > published * 0.001
