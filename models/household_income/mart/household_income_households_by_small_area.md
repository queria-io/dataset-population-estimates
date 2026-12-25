# 町丁・字等別 世帯の年間収入階級別世帯数（推計）

町丁・字等（国勢調査の小地域）別に、世帯の年間収入階級（10 区分）ごとの世帯数を推計したテーブルです。縦持ちで、1 つの町丁・字等が年収階級の 10 行になります。

町丁・字等の一般世帯（令和2年国勢調査の小地域集計、住宅に住む一般世帯）を、住宅の所有の関係で持ち家・民営借家・その他の借家（公営・UR・公社・給与住宅）に分けます。それぞれに、令和5年住宅・土地統計調査の市区町村（政令指定都市は区）の同じ所有の関係の年収分布を掛けて足します。持ち家の多い町丁・字等は年収が高めに、民営借家の多い町丁・字等は低めに出ます。年収階級を足すと町丁・字等の一般世帯数に一致します。

年収分布の取り方:
- 住宅・土地統計調査に載る市区町村（全市・特別区・政令指定都市の区と人口の多い町村）は、その市区町村の分布を使います
- 載らない町村は、都道府県の分布から、載る市区町村の分を引いた残りの分布を使います
- 所有の関係ごとの主世帯数が少ない（1,000 世帯未満）ときは、都道府県の分布を使います

local_share_ratio は市区町村の分布で配分した世帯の割合で、remainder_share_ratio は残りの分布で配分した世帯の割合です。

推計の限界:
- 市区町村の中で所有の関係が同じなら、町丁・字等によらず年収の分布は同じと仮定します。同じ市区町村の中の高級住宅地と団地の差は、所有の関係の違いの分しか出ません
- 住宅・土地統計調査には年収「不詳」の区分が無いので、年収の分からない世帯も、分かる世帯と同じ分布で配分します
- 世帯数は 2020 年、年収の分布は 2023 年の調査で、年をまたいで組み合わせています
- 住宅・土地統計調査は標本調査で、分布の元の値も推定値です
- 国勢調査で世帯が少なく秘匿された町丁・字等は世帯数が 0 で、その世帯は同じ市区町村の中の合算先（同じ字の別の丁目、字そのもの、字の外の町丁・字等）に入ります。秘匿の町丁・字等は少なく、合算先は多めに出ますが、市区町村の合計は合います。合算先が字そのもので境界に無いときは、字の下の丁目に人口で配分します。境界に丁目が 1 つも無い字の世帯は配分先が無く、集計から外れます（2020 年は小樽市の 1 字・2 世帯）
- 2020 年以降に世帯が大きく動いた地域（避難指示が解除された福島県の町村など）は、2020 年の世帯数と 2023 年の分布が食い違いやすくなります

key_code は、e_stat の境界データ boundary.small_area_boundaries の key_code と同じ体系で、地図に載せるときはそのテーブルと結合します。9 桁（字）と 11 桁（丁目）の両方を持ち、1 つの地点はどちらか一方にだけ入ります。

## English

Estimated number of households in each town and block area (small area of the national census) by annual household income class (10 classes). The table is in long format: one town and block area has 10 rows, one per income class.

The ordinary households of a town and block area (2020 Population Census small area tabulation, ordinary households living in housing) are divided by housing tenure into owner-occupied, privately rented, and other rented housing (public, UR, public corporation, and company housing). Each group is multiplied by the income distribution of the same tenure in the municipality (the ward for designated cities) from the 2023 Housing and Land Survey, and the results are summed. Areas with many owner-occupied homes come out with higher income, and areas with many privately rented homes come out lower. The income classes add up to the number of ordinary households in the town and block area.

How the income distribution is chosen:
- For a municipality listed in the Housing and Land Survey (all cities, special wards, wards of designated cities, and populous towns and villages), the distribution of that municipality is used
- For a town or village that is not listed, the distribution is what remains of the prefecture after subtracting the listed municipalities
- When the number of primary households for a tenure is small (fewer than 1,000), the distribution of the prefecture is used

local_share_ratio is the share of households allocated with the municipality distribution, and remainder_share_ratio is the share allocated with the remainder distribution.

Limits of the estimate:
- Within a municipality, the income distribution is assumed to be the same in every town and block area with the same tenure. The difference between an upscale residential area and a housing complex in the same municipality appears only as far as their tenure differs
- The Housing and Land Survey has no "unknown" income class, so households with unknown income are allocated with the same distribution as households with known income
- The number of households is from 2020 and the income distribution from the 2023 survey, so data from different years are combined
- The Housing and Land Survey is a sample survey, and the original distribution values are also estimates
- A town and block area whose census figures are suppressed because of few households has 0 households, and those households are included in the area they were merged into within the same municipality (another chome of the same aza, the aza itself, or a town and block area outside the aza). Suppressed areas are few and the merged areas come out larger, but the municipality total matches. When the merged area is the aza itself and is not in the boundary data, the households are allocated to the chome under the aza by population. Households of an aza that has no chome in the boundary data have nowhere to be allocated and drop out (in 2020, 1 aza and 2 households in Otaru City)
- In areas where households changed greatly after 2020 (for example, towns and villages in Fukushima Prefecture where evacuation orders were lifted), the 2020 household count and the 2023 distribution tend to differ

key_code uses the same system as key_code in the e_stat boundary data boundary.small_area_boundaries; join with that table to put the data on a map. It has both 9-digit codes (aza) and 11-digit codes (chome), and each location appears under only one of them.
