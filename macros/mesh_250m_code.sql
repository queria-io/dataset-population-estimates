{# 緯度・経度から 4 分の 1 地域メッシュ (250m) のコード (10 桁) を求める。
   1 次 (4 桁)・2 次 (2 桁)・3 次 (2 桁) に、2 分の 1 と 4 分の 1 の区画の番号 (1〜4、北が +2・東が +1) を続ける。 #}
{% macro mesh_250m_code(lat, lon) -%}
{%- set y = '(' ~ lat ~ ') * 1.5' -%}
{%- set x = '(' ~ lon ~ ') - 100' -%}
{%- set fy = '((' ~ y ~ ') - FLOOR(' ~ y ~ '))' -%}
{%- set fx = '((' ~ x ~ ') - FLOOR(' ~ x ~ '))' -%}
printf(
    '%02d%02d%d%d%d%d%d%d',
    FLOOR({{ y }})::INT,
    FLOOR({{ x }})::INT,
    FLOOR({{ fy }} * 8)::INT,
    FLOOR({{ fx }} * 8)::INT,
    FLOOR(({{ fy }} * 80) % 10)::INT,
    FLOOR(({{ fx }} * 80) % 10)::INT,
    CASE WHEN ({{ fy }} * 160) % 2 >= 1 THEN 2 ELSE 0 END + CASE WHEN ({{ fx }} * 160) % 2 >= 1 THEN 1 ELSE 0 END + 1,
    CASE WHEN ({{ fy }} * 320) % 2 >= 1 THEN 2 ELSE 0 END + CASE WHEN ({{ fx }} * 320) % 2 >= 1 THEN 1 ELSE 0 END + 1
)
{%- endmacro %}
