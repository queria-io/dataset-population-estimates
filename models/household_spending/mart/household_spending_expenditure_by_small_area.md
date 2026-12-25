# 町丁・字等別の消費支出（推計）

町丁・字等ごとの、住宅に住む一般世帯の 1 か月間の消費支出（円）の推計です。消費支出の合計と 10 大費目を縦に持ちます。

町丁・字等の年収階級別の世帯数（household_income.households_by_small_area）に、全国家計構造調査（2019 年、総世帯、全国）の年収階級別の 1 世帯当たり 1 か月間の支出を掛けて足します。

  支出(町丁, 費目) = Σ 年収階級ごとの世帯数 × その年収階級の 1 世帯当たり支出

家計構造調査の年収階級（50 万円刻み）は、世帯数分布で加重平均して、住宅・土地統計調査の 10 階級にまとめます。

推計の限界:
- 年収が同じなら、地域によらず支出は同じと仮定します。物価・家賃・車が必要な暮らしなどの地域差は入りません
- 町丁・字等の年収の分布そのものが推計です（household_income.households_by_small_area の説明を参照してください）
- 世帯数は 2020 年、年収の分布は 2023 年、支出は 2019 年の調査で、年をまたいで組み合わせています
- 世帯人員や世帯主の年齢は考慮しません。単身と二人以上の世帯を分けずに、総世帯の値を使います
- 秘匿の町丁・字等（is_secret）は世帯数が 0 なので支出も 0 になり、その分は合算先の町丁・字等に入ります

item_code が 2101 の行が消費支出の合計で、10 大費目（210101〜210110）を足すとほぼ一致します。費目をまたいで足すときは 2101 を除いてください。年額にするときは 12 を掛けます。

## English

Estimated monthly consumption expenditure (yen) of ordinary households living in housing, for each town and block area. The table has the total consumption expenditure and the 10 major expense items in long format.

The number of households by income class in each town and block area (household_income.households_by_small_area) is multiplied by the monthly expenditure per household by income class from the National Survey of Family Income, Consumption and Wealth (2019, all households, nationwide), and the results are summed.

  expenditure(town, item) = sum over income classes of (households in the class x expenditure per household in the class)

The income classes of the survey (in steps of 500,000 yen) are combined into the 10 classes of the Housing and Land Survey as a weighted average over the household distribution.

Limits of the estimate:
- Expenditure is assumed to be the same everywhere for the same income. Regional differences such as prices, rents, and lifestyles that require a car are not included
- The income distribution of each town and block area is itself an estimate (see the description of household_income.households_by_small_area)
- The number of households is from 2020, the income distribution from 2023, and expenditure from the 2019 survey, so data from different years are combined
- Household size and the age of the household head are not considered. The value for all households is used, without separating single-person households from households of two or more people
- A suppressed town and block area (is_secret) has 0 households, so its expenditure is also 0, and the amount is included in the area it was merged into

The row with item_code 2101 is the total consumption expenditure, and the 10 major items (210101 to 210110) add up to nearly the same value. Exclude 2101 when summing across items. Multiply by 12 for an annual amount.
