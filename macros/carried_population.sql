{# 国勢調査の人口 (census) に、国勢調査の時点の値 (expected) から別の時点の値 (estimate) までの増減を足した人口。
   減ったときは同じ割合で減らす。増えたときは増えた人数に census ÷ expected を掛けて足し、この値の上限を 1 にする。
   人の少なかった町丁に大きな集合住宅ができたとき、国勢調査と台帳のわずかな差が、増えた人数の分だけ大きくなるため。
   expected が 0 人のときは census のまま。 #}
{% macro carried_population(census, expected, estimate) -%}
    CASE
        WHEN {{ expected }} = 0 THEN {{ census }}
        WHEN {{ estimate }} <= {{ expected }} THEN {{ census }} * ({{ estimate }} / {{ expected }})
        ELSE {{ census }} + ({{ estimate }} - {{ expected }}) * LEAST({{ census }} / {{ expected }}, 1)
    END
{%- endmacro %}
