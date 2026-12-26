{{ config(database='scratch') }}
{# 国勢調査の年 (year) ごとに、建物 1 棟ごとに町丁・字等の世帯と人口を配った値 (250m メッシュに合わせる前)。
   配り方は buildings_population_by_building の説明の 1・2。
   建築年がその年より後の建物には配らない。町丁・字等は令和2年の境界で、令和7年の値は stg_small_area_crosswalk で移す。
   計算に要る列だけを持つ hidden のテーブルにして、250m メッシュに合わせる処理のメモリを減らす。 #}
{% for year in var('buildings_census_years') %}
SELECT * FROM {{ ref('int_building_allocation_' ~ year) }}
{% if not loop.last %}UNION ALL{% endif %}
{% endfor %}
