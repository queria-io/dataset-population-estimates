# 市区町村別 中学校の生徒数（3 年先までの推計）

中学校の生徒数を、市区町村（政令指定都市は区）ごとに、最新の調査年と 3 年先まで持つテーブルです。1 行が 1 つの市区町村（政令指定都市は区） × 年です。

作り方: いまいる児童生徒を 1 年に 1 学年ずつ進めます。中学 1 年生になるときだけ、市区町村ごとの「最新の年の中学 1 年生 ÷ 前の年の小学 6 年生」を掛けます。この比で、ほかの市区町村や私立の中学校への進学、進学のときの転居を反映します。2 年生と 3 年生に上がるときの増減は見ていません。前の年に小学 6 年生がいない市区町村では比を 1 とします。

3 年先までにしているのは、3 年先の中学 1 年生が、いまの小学 4 年生で、すべての学年がすでに小学校か中学校にいるためです。

使い方と限界:
- その市区町村にある中学校に通う生徒の数です。住んでいる子どもの数ではありません
- 学校基本調査の中学校の値で、義務教育学校と中等教育学校の前期課程は含みません。義務教育学校に変わる学校がある市区町村では、値が大きく外れることがあります
- 学校の新設・閉校と、大きな住宅開発による転入は見ていません
- 学校ごとの値はありません

精度: 2022・2023・2024 年を起点に同じ方法で推計し、その後の学校基本調査の値と比べた差（WAPE）です。右端は、起点の年の人数がそのまま続くとした場合です。

| 何年先か | 市区町村（1,721） | 政令指定都市の区 | 起点の年のまま（市区町村） |
| --- | --- | --- | --- |
| 1 年（2024→2025） | 0.66% | 0.75% | 1.99% |
| 2 年（2023→2025） | 1.18% | 1.25% | 3.58% |
| 3 年（2022→2025） | 1.73% | 1.72% | 5.12% |

区の境界が変わった浜松市は、2 年先と 3 年先の比較に入っていません。

出典: 文部科学省「学校基本調査」を Queria が加工して作成。

## English

Number of junior high school students by municipality (wards for designated cities) for the latest survey year and up to 3 years ahead. Each row is one municipality (ward for designated cities) × year.

Method: current pupils move up one grade each year. Only on entry to grade 1 of junior high school, the number is multiplied by "junior high school grade 1 in the latest year ÷ elementary school grade 6 in the previous year" of the municipality. This ratio reflects entry to schools in other municipalities, entry to private schools, and moves at entry. Changes between grades 1, 2 and 3 are not considered. Municipalities with no grade 6 pupils in the previous year use a ratio of 1.

The table stops at 3 years ahead because students in grade 1 three years ahead are in grade 4 of elementary school now, so every grade is already in school.

Use and limits:
- It counts students attending junior high schools located in the municipality, not children living there
- Values are for junior high schools in the School Basic Survey. Compulsory education schools and the lower division of secondary education schools are not included. Where a school becomes a compulsory education school, the estimate can be far off
- New schools, closures, and moves into large housing developments are not considered
- There are no values by school

Accuracy: the difference (WAPE) from later School Basic Survey values when the same method starts from 2022, 2023 and 2024. The last column keeps the number of the starting year.

| Years ahead | Municipalities (1,721) | Wards of designated cities | No change (municipalities) |
| --- | --- | --- | --- |
| 1 (2024→2025) | 0.66% | 0.75% | 1.99% |
| 2 (2023→2025) | 1.18% | 1.25% | 3.58% |
| 3 (2022→2025) | 1.73% | 1.72% | 5.12% |

Hamamatsu City, whose ward boundaries changed, is not in the comparison for 2 and 3 years ahead.

Source: Processed by Queria from "School Basic Survey" (Ministry of Education, Culture, Sports, Science and Technology).
