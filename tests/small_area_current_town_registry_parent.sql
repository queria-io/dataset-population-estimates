{# 小字や区に分かれた町の照合 (int_town_registry_change の match_type = 'parent') が、
   1. どの年も同じ住基の町を当てていること (年ごとに当てる町が変わると、増減の分子と分母が別の町になる)
   2. 名前でも丁目の和でも照合できた年が無い町丁・字等だけに当たっていること
   3. 住基の町の名前が国勢調査の名前の先頭と一致し、「X1」と「X10」のように数字が続く組でないこと
   を確かめる。 #}

WITH r AS (
    SELECT * FROM {{ ref('int_town_registry_change') }}
)

SELECT key_code, 'registry_name varies' AS problem
FROM r
WHERE match_type = 'parent'
GROUP BY key_code
HAVING COUNT(DISTINCT registry_name) > 1
UNION ALL
SELECT DISTINCT key_code, 'also matched by name'
FROM r
WHERE match_type = 'parent'
    AND key_code IN (SELECT key_code FROM r WHERE match_type <> 'parent')
UNION ALL
SELECT DISTINCT key_code, 'not a prefix'
FROM r
WHERE match_type = 'parent'
    AND (
        NOT STARTS_WITH(census_name, registry_name)
        OR census_name = registry_name
        OR (REGEXP_MATCHES(registry_name, '[0-9]$') AND REGEXP_MATCHES(SUBSTR(census_name, LENGTH(registry_name) + 1), '^[0-9]'))
    )
