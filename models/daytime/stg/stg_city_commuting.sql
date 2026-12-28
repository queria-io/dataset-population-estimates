{# 市区町村の夜間人口・昼間人口と、通勤・通学の流出入 (令和2年国勢調査)。e_stat から読む。
   同じ市のほかの区との行き来は、県内の流出入に入れる。 #}
SELECT
    area_code AS city_code,
    LEFT(area_code, 2) AS prefecture_code,
    SUM(value) FILTER (location_code = '0') AS nighttime_population,
    SUM(value) FILTER (location_code = '1') AS daytime_population,
    COALESCE(SUM(value) FILTER (location_code = '002'), 0) AS commuting_within,
    COALESCE(SUM(value) FILTER (location_code IN ('0031', '0032')), 0) AS outflow_in_pref,
    COALESCE(SUM(value) FILTER (location_code = '0033'), 0) AS outflow_other_pref,
    COALESCE(SUM(value) FILTER (location_code IN ('1011', '1012')), 0) AS inflow_in_pref,
    COALESCE(SUM(value) FILTER (location_code = '1013'), 0) AS inflow_other_pref
FROM e_stat.census.daytime_population_by_city
WHERE sex_code = '0'
  AND area_level IN ('city', 'ward', 'town_village')
GROUP BY ALL
