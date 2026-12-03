# dataset-population-estimates

公的統計の公表値から Queria が推計した人口のデータセットです。公表されていない細かい単位
（1km メッシュ・町丁目）の昼間人口や年収階級別の世帯数・消費支出などを、市区町村の公表値を按分して作ります。

推計値であり、統計を作った国の機関が公表した数字ではありません。人口と世帯数の表は、市区町村ごとに合計すると
公表値に一致するように作り、dbt のテストで確かめています。

## 表

- `daytime.mesh_1km`: 1km メッシュ別の昼間人口
- `daytime.small_area`: 町丁・字等別の昼間人口と従業者数
- `household_income.small_area_income`: 町丁・字等別・世帯の年間収入階級別の世帯数
- `household_spending.small_area_spending`: 町丁・字等別の1か月間の消費支出（合計と10大費目）
- `future_population.small_area_future`: 町丁・字等別の男女・年齢別の将来推計人口（2025〜2050年）

手法と限界は各表の `.tabledoc.yml` と SQL の冒頭に書いています。

## 作り方

元の数字は Queria の [e_stat](https://github.com/queria-io/dataset-e-stat) と [ipss](https://github.com/queria-io/dataset-ipss) データセットを
`profiles.yml` で読み取り専用で ATTACH して、`stg` のモデルで読みます。公表値の取得は e_stat と ipss が行うので、ここでは取得しません。

```bash
uv sync
git clone https://github.com/queria-io/dataset-shared.git shared   # 初回のみ
scripts/build.sh   # dbt build → Queria へ公開
```
