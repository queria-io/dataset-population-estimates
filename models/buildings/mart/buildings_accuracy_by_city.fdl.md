---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: buildings.accuracy_by_city
title:
  ja: 市区町村別 建物ごとの推計の元データと精度
  en: Source data and accuracy of the building estimates by municipality
description:
  ja: 'buildings.population_by_building の、市区町村ごとの覆い具合（国勢調査の人口のうち建物に配れた割合、PLATEAU と地理院の建物の数）と精度（250m
    メッシュで比べた誤差）のテーブルです。


    - 精度は 2020 年だけです。2025 年の 250m メッシュはまだ公表されていないので、2025 年の行の精度の列は NULL です

    - 人口の誤差は 250m メッシュに合わせる前の推計、65 歳以上の誤差は合わせた後の推計で測っています'
  en: 'Coverage (share of the census population allocated to buildings, and numbers
    of PLATEAU and GSI buildings) and accuracy (errors against the 250m mesh) of buildings.population_by_building
    for each municipality.


    - Accuracy is only for 2020. The 2025 250m mesh data is not yet published, so
    the accuracy columns are NULL in the 2025 rows

    - The population error is measured on the estimate before fitting to the 250m
    mesh, and the error for 65 and over on the estimate after fitting'
primary_key:
- year
- city_code
topics:
- 建物
- 人口
- 推計
- 精度
columns:
- name: year
  title:
    ja: 国勢調査の年
    en: Census year
  description:
    ja: 2020 年（令和2年）と 2025 年（令和7年）
    en: 2020 and 2025
- name: city_code
  title:
    ja: 市区町村コード（5桁）
    en: Municipality code (5 digits)
  description:
    ja: 町丁・字等のコードの先頭 5 桁。政令指定都市は区
    en: First 5 digits of the small area code. Wards for designated cities
  entity: jp.city
- name: census_population
  title:
    ja: 国勢調査の人口
    en: Census population
  description:
    ja: 令和2年の境界に移した町丁・字等の人口の合計
    en: Sum of small area population moved to the 2020 boundaries
- name: allocated_population
  title:
    ja: 建物に配れた人口
    en: Population allocated to buildings
- name: allocated_share
  title:
    ja: 建物に配れた割合
    en: Share allocated to buildings
  description:
    ja: allocated_population ÷ census_population
    en: allocated_population / census_population
- name: buildings
  title:
    ja: 建物の数
    en: Buildings
  description:
    ja: 世帯か人口が配られた建物の数
    en: Number of buildings that received households or population
- name: plateau_buildings
  title:
    ja: PLATEAU の建物の数
    en: PLATEAU buildings
- name: gsi_buildings
  title:
    ja: 地理院の建物の数
    en: GSI buildings
- name: meshes
  title:
    ja: 比べた 250m メッシュの数
    en: Compared 250m meshes
  description:
    ja: 秘匿・合算の無いメッシュのうち、推計の人口の 95% 以上がこの市区町村に入るメッシュ
    en: Meshes without suppression or merging, where 95% or more of the estimated
      population is in this municipality
- name: mesh_census_population
  title:
    ja: 比べたメッシュの国勢調査の人口
    en: Census population of compared meshes
- name: wape
  title:
    ja: 人口の誤差（WAPE）
    en: Population error (WAPE)
  description:
    ja: Σ|推計 − 国勢調査| ÷ Σ国勢調査。250m メッシュに合わせる前の推計
    en: Sum of absolute errors divided by the census population, before fitting to
      the 250m mesh
- name: correlation
  title:
    ja: 人口の相関係数
    en: Population correlation
  description:
    ja: メッシュの推計と国勢調査の相関係数
    en: Correlation between estimates and the census over meshes
- name: wape_65_over
  title:
    ja: 65 歳以上の誤差（WAPE）
    en: Error for 65 and over (WAPE)
  description:
    ja: 250m メッシュに合わせた後の推計
    en: After fitting to the 250m mesh
---
# 市区町村別 建物ごとの推計の元データと精度

buildings.population_by_building が、市区町村ごとにどの建物から作られ、どれくらい当たっているかを示すテーブルです。使いづらい地域を見分けるのに使います。

覆い具合: census_population は国勢調査の人口（令和2年の境界に移した町丁・字等の合計）、allocated_population は建物に配れた人口です。建物の無い町丁・字等の人口は配れません。plateau_buildings と gsi_buildings は、人が配られた建物の元データ別の数です。PLATEAU の無い市区町村は地理院の建物だけで、用途と階数が分からないので誤差が大きくなります。

精度（2020 年）: 250m メッシュに合わせる前の推計を 250m メッシュで足し、国勢調査の 250m メッシュの人口と比べます。比べるのは、秘匿・合算の無いメッシュのうち、推計の人口の 95% 以上が 1 つの市区町村に入るメッシュです。wape は Σ|推計 − 国勢調査| ÷ Σ国勢調査です。65 歳以上（wape_65_over）は、メッシュに合わせた後の推計で同じように比べます。2020 年の全国の値は、人口の WAPE が 18.4%（PLATEAU の建物が半分以上の 432 市区町村で 15.5%、地理院の建物だけの 1,067 市区町村で 21.9%）、65 歳以上の WAPE が 19.3% です。

2025 年の 250m メッシュはまだ公表されていないので、2025 年の行の精度の列は NULL です。2025 年も同じ方法で作っているので、2020 年の精度を目安にしてください。
