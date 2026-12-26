{# 町丁・字等の一般世帯数の内訳 (令和2年・令和7年国勢調査)。area_code はその年の町丁・字等のコード。令和7年の秘匿の値 (NULL) は 0 にする。
  variable ごとに category を足すと一般世帯数になる。
   household_size: 世帯人員 1〜5 人と 6 人以上
   family_type: 夫婦のみ・夫婦と子供・ひとり親と子供 (核家族のうち残り)・核家族以外の親族・非親族と単独
   with_under_6・with_under_18・with_65_over: その年齢の世帯員のいる世帯 (yes) といない世帯 (no) #}
WITH size AS (
{% for year, suffix in [(2020, ''), (2025, '_2025')] %}
    SELECT {{ year }} AS year, area_code, item_code, COALESCE(value, 0) AS value
    FROM e_stat.census.households_by_size_and_small_area{{ suffix }}
    WHERE LENGTH(area_code) IN (9, 11) AND item_code BETWEEN '0010' AND '0060'
    {% if not loop.last %}UNION ALL{% endif %}
{% endfor %}
),

family AS (
{% for year, suffix in [(2020, ''), (2025, '_2025')] %}
    SELECT {{ year }} AS year, area_code, item_code, COALESCE(value, 0) AS value
    FROM e_stat.census.households_by_family_type_and_small_area{{ suffix }}
    WHERE LENGTH(area_code) IN (9, 11) AND item_code IS NOT NULL
    {% if not loop.last %}UNION ALL{% endif %}
{% endfor %}
),

size_wide AS (
    PIVOT size ON item_code IN ('0010', '0020', '0030', '0040', '0050', '0060') USING SUM(value) GROUP BY year, area_code
),

family_wide AS (
    PIVOT family ON item_code IN ('0010', '0020', '0030', '0040', '0050', '0060', '0070', '0080', '0090') USING SUM(value) GROUP BY year, area_code
)

SELECT year, area_code, 'household_size' AS variable, category, households
FROM size_wide
CROSS JOIN LATERAL (VALUES
    ('1', "0020"), ('2', "0030"), ('3', "0040"), ('4', "0050"), ('5', "0060"),
    ('6_over', "0010" - "0020" - "0030" - "0040" - "0050" - "0060")
) AS t (category, households)

UNION ALL

SELECT year, area_code, variable, category, households
FROM family_wide
CROSS JOIN LATERAL (VALUES
    ('family_type', 'couple_only', "0040"),
    ('family_type', 'couple_and_children', "0050"),
    ('family_type', 'single_parent', "0030" - "0040" - "0050"),
    ('family_type', 'other_relatives', "0060"),
    ('family_type', 'non_relatives_and_one_person', "0010" - "0020"),
    ('with_under_6', 'yes', "0070"),
    ('with_under_6', 'no', "0010" - "0070"),
    ('with_under_18', 'yes', "0080"),
    ('with_under_18', 'no', "0010" - "0080"),
    ('with_65_over', 'yes', "0090"),
    ('with_65_over', 'no', "0010" - "0090")
) AS t (variable, category, households)
