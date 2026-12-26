{# 昼間人口の年齢階級 (01 = 15歳未満、02 = 15〜19歳 から5歳ごと、14 = 75歳以上) を 5 区分にまとめる。 #}
{% macro daytime_age_class(column) -%}
CASE WHEN {{ column }} = '01' THEN '1' WHEN {{ column }} <= '03' THEN '2' WHEN {{ column }} <= '07' THEN '3' WHEN {{ column }} <= '11' THEN '4' ELSE '5' END
{%- endmacro %}
