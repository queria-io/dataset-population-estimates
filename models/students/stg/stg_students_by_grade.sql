{# 市区町村 (政令指定都市は区) × 学年の児童生徒数 (学校基本調査、毎年 5 月 1 日、国公私立の計)。
   step は小学 1 年 = 1 … 小学 6 年 = 6、中学 1 年 = 7 … 中学 3 年 = 9。 #}
SELECT area_code AS city_code, year, grade + CASE school_type WHEN 'junior_high' THEN 6 ELSE 0 END AS step, SUM(students) AS students
FROM e_stat.school.students_by_grade_and_city_annual
WHERE sex_code = '0' AND grade > 0 AND area_level IN ('municipality', 'ward')
GROUP BY ALL
