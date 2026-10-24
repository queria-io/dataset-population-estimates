{# 内訳から組み立てた staying + commuting_in が公表昼間人口 A6107 に一致すること。
   内訳の恒等式が崩れたら (統計表の区分が変わったなど)、配る総量そのものが狂う。 #}
SELECT city_code, staying + commuting_in AS composed, daytime_official
FROM {{ ref('municipal_daytime_control') }}
WHERE ABS(staying + commuting_in - daytime_official) > 0.5
