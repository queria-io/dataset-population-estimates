{# 町丁・字の名前を、統計ごとの表記の違いを除いた形にする。空白・かっこ書き・大字と字・ケとヶとが・の乃之・漢数字の丁目をそろえる。 #}
{% macro town_name(column) %}
(
    WITH plain AS (
        SELECT REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(
            TRANSLATE({{ column }}, '０１２３４５６７８９　（）－ーヶケがヵカ之のノツッ', '0123456789 ()--ががががが乃乃乃つつ'),
            '\s|\(.*?\)|-', '', 'g'), '^(大字|字)', ''), '大字', '') AS name
    ),

    numbered AS (
        SELECT name, REGEXP_EXTRACT(name, '([一二三四五六七八九十]+)丁目', 1) AS number FROM plain
    )

    SELECT
        CASE
            WHEN number = '' THEN name
            ELSE REPLACE(name, number || '丁目', (
                CASE WHEN number NOT LIKE '%十%' THEN 0 WHEN number LIKE '十%' THEN 10 ELSE 10 * STRPOS('一二三四五六七八九', number[1]) END
                + CASE WHEN number LIKE '%十' THEN 0 ELSE STRPOS('一二三四五六七八九', number[-1]) END
            )::VARCHAR || '丁目')
        END
    FROM numbered
)
{% endmacro %}
