{{ config(database='scratch') }}
{# 令和7年国勢調査 (2025 年) の、建物ごとに世帯と人口を配った値。中身は building_allocation マクロ。 #}
{{ building_allocation(2025) }}
