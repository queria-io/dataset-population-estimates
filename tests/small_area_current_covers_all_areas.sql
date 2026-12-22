{# 境界データの町丁・字等が、住民基本台帳のどの年にも current_population.population_by_small_area に載っていること。 #}
SELECT a.key_code, y.year
FROM (SELECT DISTINCT key_code FROM {{ ref('stg_small_area') }}) AS a
CROSS JOIN (SELECT DISTINCT year FROM {{ ref('stg_registry_population_by_age') }}) AS y
WHERE NOT EXISTS (
    SELECT 1 FROM {{ ref('current_population_population_by_small_area') }} AS c
    WHERE c.key_code = a.key_code AND c.year = y.year
)
