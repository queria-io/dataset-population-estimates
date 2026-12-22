{# 年齢の3区分 (15歳未満・15〜64歳・65歳以上) を足すと人口になること。 #}
SELECT key_code, year, population, population_under_15, population_15_64, population_65_over
FROM {{ ref('current_population_population_by_small_area') }}
WHERE ABS(COALESCE(population_under_15, 0) + COALESCE(population_15_64, 0) + COALESCE(population_65_over, 0) - population) > 0.2
