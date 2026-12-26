{# 町丁別の住民基本台帳がある地域の、国勢調査の町丁・字等ごとの住基の人口 (その年の1月1日と 2021 年1月1日)。
   東京都 (pref_tokyo)、札幌市 (sapporo)、仙台市 (sendai)、さいたま市 (saitama)、千葉市 (chiba)、
   横浜市 (kanagawa_yokohama)、川崎市 (kanagawa_kawasaki)、名古屋市 (nagoya)、堺市 (sakai)、神戸市 (kobe)、
   広島市 (hiroshima)、北九州市 (kitakyushu)、福岡市 (fukuoka)、富山市 (toyama)、豊田市 (toyota)、
   吹田市 (suita)、尼崎市 (amagasaki)、函館市 (hakodate)、水戸市 (mito)、宇都宮市 (utsunomiya)、川越市 (saitama_kawagoe)、
   柏市 (kashiwa)、福井市 (fukui)、岐阜市 (gifu)、豊中市 (toyonaka)、久留米市 (kurume)、大津市 (otsu)、
   旭川市 (asahikawa)、青森市 (aomori)、越谷市 (koshigaya)、金沢市 (kanazawa)、甲府市 (kofu)、奈良市 (nara)、
   鳥取市 (tottori)、松江市 (matsue)、倉敷市 (kurashiki)、福山市 (fukuyama)、下関市 (shimonoseki) の
   stats.town_population を使う。

   時点: 各年の1月1日に最も近い時点 (前後 183 日以内) を使う。東京都・札幌市・仙台市・さいたま市・
   名古屋市・豊田市・水戸市・川越市・福井市・豊中市・久留米市・旭川市・青森市・越谷市・金沢市は1月1日、千葉市・横浜市・川崎市・
   堺市・神戸市・広島市・富山市・吹田市・函館市・甲府市・鳥取市・松江市・倉敷市・下関市は 12 月末、北九州市・尼崎市・福山市は3月末、
   奈良市は4月1日、福岡市は 12 月末 (2023 年まで) と9月末 (2024 年から)、宇都宮市は
   3月末 (2022 年まで) と 12 月末 (2023 年から)、柏市は3月末 (2021 年) と 12 月末 (2022 年から)、岐阜市は前年の
   10 月1日、大津市は3月末 (2024 年まで) と前年の9月末 (2025 年から)。1月1日とのずれは、
   mart で区市町村ごとに市区町村の住基の1月1日の合計に合わせるときに、区市町村の伸びの分は消える。
   残るのは区市町村の中の町丁・字等の増減の時点のずれだけ。

   住基の町丁には国勢調査の町丁・字等のコードが無いので、区市町村ごとに名前で照合する。
   名前は両方を同じ規則で正規化する: 全角の数字と括弧を半角に、空白を除き、括弧書き
   (「(住居表示未実施地区)」など) と先頭の「大字」を除き、「条」「丁目」「区」と名前の末尾の「丁」の前の漢数字と、
   名前の末尾の「第」の後の漢数字を算用数字に (「十」を使う書き方と「一〇」のような位取りの書き方の両方)、
   「ケ」を「ヶ」にする。同じ区市町村で正規化した名前が同じ住基の行は足す。
   名前が一致しない国勢調査の町丁・字等は、住基の「その名前 + N丁目」の行の和を当てる (国勢調査が
   丁目をまとめて1つの町丁・字等にしている地域)。途中の年に町の行が無くなって丁目の行だけになる町は、
   どの年も町の行と丁目の行の和を当てる。住居表示の実施で町の一部が新しい丁目になると、町の行には残りの区域の人口だけが載る。
   国勢調査に無い丁目の行 (「南大谷1丁目」) は、名前から「N丁目」を除いた町 (「南大谷」) の行に足す。どの年もそのどちらでも照合できない国勢調査の町丁・字等は、
   名前が「住基の名前 + 何か」の形なら、2021 年の住基で決めたその町の行を当てる (国勢調査が住基の町を小字や区に
   分けている地域。増減の割合はその町と同じになる)。年ごとに照合するので、町名が変わった町丁は
   変わった年から照合できなくなる。 #}

WITH registry_raw AS (
    SELECT make_date(year, 1, 1) AS as_of_date, city_code, street_address AS name, population_total AS population
    FROM pref_tokyo.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    -- 名古屋市と横浜市は町丁目の行と、その下の丁目の行の両方を持つ (名前が違うので二重にはならない)
    SELECT as_of_date, city_code, street_address, population_total
    FROM nagoya.stats.town_population
    WHERE row_type IN ('町丁目', '丁目・字')
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM sapporo.stats.town_population
    WHERE row_type = '町丁目' AND as_of_date <> '2021-01-01'
    UNION ALL
    -- 札幌市が公開している 2021 年1月1日のファイルは、中身が 2021 年4月1日のファイルと同じ。
    -- 2021 年1月1日は、前後の 2020 年10月1日と 2021 年4月1日の平均にする
    SELECT DATE '2021-01-01', city_code, street_address, SUM(population_total) / 2
    FROM sapporo.stats.town_population
    WHERE row_type = '町丁目' AND as_of_date IN ('2020-10-01', '2021-04-01')
    GROUP BY city_code, street_address
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM fukuoka.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM kanagawa_yokohama.stats.town_population
    WHERE row_type IN ('町丁目', '丁目')
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM kanagawa_kawasaki.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM kobe.stats.town_population
    WHERE row_type = '町丁目'
    UNION ALL
    -- 仙台市は 2010 年から字の行を町丁目 (大字計) の下に持つ。町丁目の行だけを使う
    SELECT as_of_date, city_code, street_address, population_total
    FROM sendai.stats.town_population
    WHERE row_type = '町丁目'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM saitama.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM chiba.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM hiroshima.stats.town_population
    WHERE row_type = '町丁目'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM kitakyushu.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    -- 堺市は町丁目の行と、その下の丁目の行の両方を持つ。丁目に入らない人口の行
    -- (「日置荘北町(丁目なし)」) は、括弧書きを除くと親の町丁目と同じ名前になって二重になるので使わない
    SELECT as_of_date, city_code, street_address, population_total
    FROM sakai.stats.town_population
    WHERE row_type = '町丁目' OR (row_type = '丁目' AND street_address NOT LIKE '%(丁目なし)')
    UNION ALL
    -- 豊田市は町の行の下に、丁目・字・町名のみの行を持つ。町・丁目・字の行を使う (名前が違うので二重にはならない)。
    -- 町名のみの行 (「大成町(町名のみ)」) は、括弧書きを除くと町と同じ名前になって二重になるので使わない
    -- このため、国勢調査が丁目と並べて町名だけの町丁・字等を置く町 (丁目に入らない残りの区域) には、町全体の増減が当たる
    SELECT as_of_date, city_code, street_address, population_total
    FROM toyota.stats.town_population
    WHERE row_type IN ('町', '丁目', '字')
    UNION ALL
    -- 富山市・吹田市・尼崎市は町丁の行だけを使う。富山市は同じ名前の町丁が別の地区にもあり、
    -- 尼崎市は複数の地区に分かれた町丁に「(立花地区)」のような括弧書きを付けている。どちらも名前ごとに足す
    SELECT as_of_date, city_code, street_address, population_total
    FROM toyama.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM suita.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM amagasaki.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    -- 函館市・水戸市・宇都宮市・川越市・柏市・福井市・岐阜市は町丁の行だけを使う。川越市・岐阜市は同じ名前の
    -- 町丁の行が別の地区にもある (川越市は1つの町が複数の地区に分かれて載る)。名前ごとに足すので二重には
    -- ならない。函館市は「東山町」と「東山1丁目」のように「〜町」と丁目の行が両方あるが、別の区域で名前が違うので
    -- 二重にはならない
    SELECT as_of_date, city_code, street_address, population_total
    FROM hakodate.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM mito.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM utsunomiya.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM saitama_kawagoe.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM kashiwa.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM fukui.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM gifu.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    -- 豊中市・久留米市・大津市は町丁の行だけを使う。大津市は2つの学区に分かれる町丁に「(堅田)」のように学区を
    -- 括弧書きで付けている。名前ごとに足すので二重にはならない。大津市の 2021 年までの小さい町丁が近隣と
    -- 合算された行 (「A・B」) は国勢調査の町丁・字等の名前と一致せず、その町丁は照合できない。
    -- 久留米市は全市の行が無く、町丁の行だけがある
    SELECT as_of_date, city_code, street_address, population_total
    FROM toyonaka.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM kurume.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM otsu.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    -- 旭川市・青森市・越谷市・金沢市・甲府市・奈良市・鳥取市・松江市・倉敷市・福山市・下関市は町丁の行だけを使う。
    -- 越谷市・奈良市は地区の行を、倉敷市は地区と小地区の行を、松江市・鳥取市は地域の行を町丁の上に持つ。
    -- 金沢市は同じ名前の町丁の行が 2 つある町がある。名前ごとに足すので二重にはならない
    SELECT as_of_date, city_code, street_address, population_total
    FROM asahikawa.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM aomori.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM koshigaya.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM kanazawa.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM kofu.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM nara.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM tottori.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM matsue.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM kurashiki.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM fukuyama.stats.town_population
    WHERE row_type = '町丁'
    UNION ALL
    SELECT as_of_date, city_code, street_address, population_total
    FROM shimonoseki.stats.town_population
    WHERE row_type = '町丁'
),

-- 区市町村ごとに、各年の1月1日に最も近い時点
dates AS (
    SELECT DISTINCT city_code, as_of_date FROM registry_raw
),

target_years AS (
    SELECT d.city_code, y.year, d.as_of_date
    FROM dates AS d
    CROSS JOIN range(2021, (SELECT YEAR(MAX(as_of_date)) + 2 FROM dates)) AS y(year)
    WHERE ABS(DATE_DIFF('day', d.as_of_date, make_date(y.year::INTEGER, 1, 1))) <= 183
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY d.city_code, y.year
        ORDER BY ABS(DATE_DIFF('day', d.as_of_date, make_date(y.year::INTEGER, 1, 1))), d.as_of_date
    ) = 1
),

registry AS (
    SELECT t.year, r.city_code, r.name, r.population
    FROM registry_raw AS r
    INNER JOIN target_years AS t ON t.city_code = r.city_code AND t.as_of_date = r.as_of_date
),

census AS (
    SELECT key_code, ANY_VALUE(city_code) AS city_code, ANY_VALUE(area_name) AS name, SUM(population) AS population
    FROM {{ ref('stg_small_area') }}
    WHERE city_code IN (SELECT DISTINCT city_code FROM registry)
    GROUP BY key_code
),

names AS (
    SELECT DISTINCT name FROM registry
    UNION
    SELECT DISTINCT name FROM census
),

-- 1〜99 の漢数字 (「一」「十」「二十三」…)
kanji AS (
    SELECT
        n,
        CASE WHEN n >= 20 THEN SUBSTR('一二三四五六七八九', n // 10, 1) ELSE '' END
            || CASE WHEN n >= 10 THEN '十' ELSE '' END
            || CASE WHEN n % 10 > 0 THEN SUBSTR('一二三四五六七八九', n % 10, 1) ELSE '' END AS k
    FROM range(1, 100) AS t(n)
    UNION ALL
    -- 位取りの書き方 (「一〇」「一三」)
    SELECT n, SUBSTR('〇一二三四五六七八九', n // 10 + 1, 1) || SUBSTR('〇一二三四五六七八九', n % 10 + 1, 1)
    FROM range(10, 100) AS t(n)
),

stripped AS (
    SELECT
        name,
        REGEXP_REPLACE(
            REGEXP_REPLACE(
                REPLACE(REPLACE(TRANSLATE(name, '０１２３４５６７８９（）', '0123456789()'), ' ', ''), '　', ''),
                '\([^)]*\)', '', 'g'
            ),
            '^大字', ''
        ) AS s
    FROM names
),

-- 「北一条西十五丁目」→「北1条西十五丁目」
jou AS (
    SELECT
        s.name,
        CASE
            WHEN k.n IS NULL THEN s.s
            ELSE REGEXP_REPLACE(s.s, '[一二三四五六七八九十]+条', k.n || '条')
        END AS s
    FROM stripped AS s
    LEFT JOIN kanji AS k ON k.k = REGEXP_EXTRACT(s.s, '([一二三四五六七八九十]+)条', 1)
),

-- 「北1条西十五丁目」→「北1条西15丁目」
chome AS (
    SELECT
        s.name,
        CASE
            WHEN k.n IS NULL THEN s.s
            ELSE REGEXP_REPLACE(s.s, '[一二三四五六七八九十]+丁目', k.n || '丁目')
        END AS s
    FROM jou AS s
    LEFT JOIN kanji AS k ON k.k = REGEXP_EXTRACT(s.s, '([一二三四五六七八九十]+)丁目', 1)
),

-- 名前の末尾の「丁」: 「中百舌鳥町六丁」→「中百舌鳥町6丁」。町名の中の「八丁堀」などは変えない
tyou AS (
    SELECT
        s.name,
        CASE
            WHEN k.n IS NULL THEN s.s
            ELSE REGEXP_REPLACE(s.s, '[一二三四五六七八九十]+丁$', k.n || '丁')
        END AS s
    FROM chome AS s
    LEFT JOIN kanji AS k ON k.k = REGEXP_EXTRACT(s.s, '([一二三四五六七八九十]+)丁$', 1)
),

-- 「高屋敷二区」「五福一〇区」→「高屋敷2区」「五福10区」
ku AS (
    SELECT
        s.name,
        CASE
            WHEN k.n IS NULL THEN s.s
            ELSE REGEXP_REPLACE(s.s, '[一二三四五六七八九十〇]+区', k.n || '区')
        END AS s
    FROM tyou AS s
    LEFT JOIN kanji AS k ON k.k = REGEXP_EXTRACT(s.s, '([一二三四五六七八九十〇]+)区', 1)
),

-- 名前の末尾の「第」の後: 「新庄町第四」→「新庄町第4」
normalized AS (
    SELECT
        s.name,
        REPLACE(
            CASE
                WHEN k.n IS NULL THEN s.s
                ELSE REGEXP_REPLACE(s.s, '第[一二三四五六七八九十〇]+$', '第' || k.n)
            END,
            'ケ', 'ヶ'
        ) AS name_norm
    FROM ku AS s
    LEFT JOIN kanji AS k ON k.k = REGEXP_EXTRACT(s.s, '第([一二三四五六七八九十〇]+)$', 1)
),

registry_norm AS (
    SELECT r.year, r.city_code, n.name_norm, SUM(r.population) AS population
    FROM registry AS r
    INNER JOIN normalized AS n ON n.name = r.name
    GROUP BY ALL
),

census_norm AS (
    SELECT c.key_code, c.city_code, n.name_norm
    FROM census AS c
    INNER JOIN normalized AS n ON n.name = c.name
),

-- 国勢調査の名前と一致する行 (by_name) と、「その名前 + N丁目」の行の和 (by_chome)
name_candidates AS (
    SELECT
        c.key_code, c.name_norm, r.year,
        SUM(r.population) FILTER (WHERE NOT r.is_chome) AS by_name,
        SUM(r.population) FILTER (WHERE r.is_chome) AS by_chome
    FROM census_norm AS c
    INNER JOIN (
        SELECT year, city_code, name_norm AS name, FALSE AS is_chome, population FROM registry_norm
        UNION ALL
        SELECT year, city_code, REGEXP_REPLACE(name_norm, '[0-9]+丁目$', ''), TRUE, population
        FROM registry_norm
        WHERE REGEXP_MATCHES(name_norm, '.[0-9]+丁目$')
    ) AS r ON r.city_code = c.city_code AND r.name = c.name_norm
    GROUP BY ALL
),

-- 令和2年の国勢調査に無い丁目の行を、名前から「N丁目」を除いた町に足す。「富田町大字千音寺」のような町は、最後の「大字」の
-- 後ろの名前で探す。当てはまる町が複数あれば、2020 年の人口が最も多い町に足す
new_chome AS (
    SELECT p.key_code, r.year, SUM(r.population) AS population
    FROM registry_norm AS r
    INNER JOIN (
        SELECT n.key_code, n.city_code, REGEXP_REPLACE(n.name_norm, '^.*大字', '') AS base
        FROM census_norm AS n
        INNER JOIN census AS c ON c.key_code = n.key_code
        QUALIFY ROW_NUMBER() OVER (PARTITION BY n.city_code, base ORDER BY c.population DESC, n.key_code) = 1
    ) AS p ON p.city_code = r.city_code AND p.base = REGEXP_REPLACE(r.name_norm, '[0-9]+丁目$', '')
    WHERE REGEXP_MATCHES(r.name_norm, '.[0-9]+丁目$')
      AND NOT EXISTS (SELECT 1 FROM census_norm AS n WHERE n.city_code = r.city_code AND n.name_norm = r.name_norm)
    GROUP BY ALL
),

-- どの年も名前が一致すればその行 (と新しい丁目の行の和)、どの年も一致しなければ丁目の和を使う。途中の年に町の行が無くなって丁目の行だけになる
-- (または逆の) 町は、どの年も両方の和を使う。年ごとに使う行を変えると、もとからあった丁目の人が、その年に増えたことになるため
matched_name AS (
    SELECT
        c.key_code, c.year,
        CASE match_type
            WHEN 'name' THEN by_name + COALESCE(n.population, 0)
            WHEN 'chome' THEN by_chome
            ELSE COALESCE(by_name, 0) + COALESCE(by_chome, 0)
        END AS population,
        match_type,
        name_norm AS census_name,
        name_norm || CASE match_type WHEN 'name' THEN '' WHEN 'chome' THEN 'N丁目' ELSE ' + N丁目' END AS registry_name
    FROM (
        SELECT
            *,
            CASE
                WHEN BOOL_AND(by_name IS NOT NULL) OVER (PARTITION BY key_code) THEN 'name'
                WHEN BOOL_AND(by_name IS NULL) OVER (PARTITION BY key_code) THEN 'chome'
                ELSE 'name_and_chome'
            END AS match_type
        FROM name_candidates
    ) AS c
    LEFT JOIN new_chome AS n ON n.key_code = c.key_code AND n.year = c.year
),

-- どの年も名前でも丁目の和でも照合できない国勢調査の町丁・字等は、名前が「住基の名前 + 何か」の形なら、
-- その住基の町の行を当てる (国勢調査が住基の町を小字や区に分けている地域)。当てる住基の町は 2021 年の住基で
-- 1つに決め (当てはまる名前が複数あれば最も長いもの)、どの年もその町の行を使う。年ごとに当てる町が変わると、
-- 増減の前と後が別の町になるため。「X1」と「X10」のように数字が続く名前は当てない
parent AS (
    SELECT c.key_code, c.city_code, c.name_norm AS census_name, r.name_norm
    FROM census_norm AS c
    INNER JOIN registry_norm AS r
        ON r.city_code = c.city_code
        AND r.year = 2021
        AND STARTS_WITH(c.name_norm, r.name_norm)
        AND c.name_norm <> r.name_norm
        AND NOT (REGEXP_MATCHES(r.name_norm, '[0-9]$') AND REGEXP_MATCHES(SUBSTR(c.name_norm, LENGTH(r.name_norm) + 1), '^[0-9]'))
    WHERE c.key_code NOT IN (SELECT key_code FROM matched_name)
    QUALIFY ROW_NUMBER() OVER (PARTITION BY c.key_code ORDER BY LENGTH(r.name_norm) DESC) = 1
),

matched AS (
    SELECT * FROM matched_name
    UNION ALL
    SELECT p.key_code, r.year, r.population, 'parent', p.census_name, p.name_norm
    FROM parent AS p
    INNER JOIN registry_norm AS r ON r.city_code = p.city_code AND r.name_norm = p.name_norm
)

SELECT
    m.key_code,
    m.year,
    m.population,
    f.population AS population_2021,
    -- 照合のしかた ('name': 名前が一致、'chome': 丁目の和、'name_and_chome': 町の行と丁目の和、'parent': 小字や区に分かれた町) と、
    -- 照合した国勢調査・住基の正規化した名前。検査 (small_area_current_town_registry_parent) が使う
    m.match_type,
    m.census_name,
    m.registry_name
FROM matched AS m
INNER JOIN matched AS f ON f.key_code = m.key_code AND f.year = 2021
WHERE f.population > 0
