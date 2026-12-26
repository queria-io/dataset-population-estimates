{{ config(database='scratch') }}
{# 令和2年国勢調査 (2020 年) の、建物ごとに世帯と人口を配った値。中身は building_allocation マクロ。 #}
{{ building_allocation(2020) }}
