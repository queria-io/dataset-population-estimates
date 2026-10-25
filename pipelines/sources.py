"""推計の元になる公表値を Queria の e_stat・ipss データセットから取り出す。

推計はすべて公表値から作る。元の数字を取り直すのは e_stat の仕事なので、ここでは
公開済みの表を読むだけにする。

出力 (data/e_stat/):
- mesh_population.parquet: 1km メッシュの夜間人口 (令和2年国勢調査の人口総数)
- mesh_employees.parquet: 1km メッシュの事業所数・従業者数 (平成28年経済センサス、A～R 全産業)
- municipal.parquet: 市区町村の昼間人口の内訳 (社会・人口統計体系 A6101〜A6107、2020 年)
- mesh_1km.parquet: 1km メッシュのポリゴン
- small_area.parquet: 町丁・字等のポリゴンと人口 (9 桁の字と 11 桁の丁目)
- housing_survey.parquet: 市区町村の年収階級・住宅の所有の関係別主世帯数 (令和5年住宅・土地統計調査)
- small_area_tenure.parquet: 町丁・字等の住宅の所有の関係別一般世帯数と秘匿・合算区分 cat02 (令和2年国勢調査)
- household_spending.parquet: 全国の年間収入階級別 1世帯当たり1か月間の消費支出と10大費目 (2019年全国家計構造調査)
- small_area_age.parquet: 町丁・字等の男女・5歳階級別人口 (0〜74歳と75歳以上、令和2年国勢調査)
- future_population.parquet: 市区町村の男女・5歳階級別の将来推計人口 2020〜2050年 (社人研 令和5年推計、ipss データセット)
"""

import logging
import os
from pathlib import Path

import queria

logger = logging.getLogger("pipelines")

OUTPUT_DIR = Path("data/e_stat")

QUERIES = {
    "mesh_population": """
        SELECT mesh_code, SUM(value) AS nighttime_population
        FROM e_stat.census.population_mesh_1km
        WHERE cat01 = '0010'
        GROUP BY mesh_code
    """,
    "mesh_employees": """
        SELECT
            mesh_code,
            SUM(CASE WHEN cat01 = '0200' THEN value END) AS employees,
            SUM(CASE WHEN cat01 = '0010' THEN value END) AS establishments
        FROM e_stat.economic_census.establishment_mesh_1km
        WHERE cat01 IN ('0010', '0200')
        GROUP BY mesh_code
    """,
    "municipal": """
        SELECT area AS city_code, cat01, value
        FROM e_stat.ssds.a_municipal_population
        WHERE year = 2020
          AND cat01 IN ('A1101', 'A6101', 'A6102', 'A6103', 'A6104', 'A6105', 'A6106', 'A6107')
    """,
    "mesh_1km": """
        SELECT mesh_code, geometry
        FROM e_stat.boundary.mesh_1km
    """,
    "small_area": """
        SELECT
            key_code,
            prefecture_code || city_code AS city_code,
            prefecture_name,
            city_name,
            area_name,
            jinko,
            geometry
        FROM e_stat.boundary.small_area
        WHERE LENGTH(key_code) IN (9, 11)
    """,
    "housing_survey": """
        SELECT
            area,
            area_level,
            tenure_code,
            income_class_code,
            income_class,
            income_lower,
            income_upper,
            households
        FROM e_stat.housing_survey.municipality_income_tenure
        WHERE tenure_code IN ('1', '21', '22', '23', '24')
          AND income_class_code <> '00'
    """,
    "small_area_tenure": """
        SELECT area AS key_code, cat01, cat02, value
        FROM e_stat.census.census_small_area_housing
        WHERE cat01 IN ('0010', '0020', '0030')
          AND LENGTH(area) IN (9, 11)
    """,
    "household_spending": """
        SELECT income_class_code, income_lower, income_upper, item_code, item_name, expenditure, households
        FROM e_stat.household_structure.income_class_expenditure
        WHERE NOT is_reclassified
          AND income_class_code <> '00'
    """,
    "small_area_age": """
        SELECT area AS key_code, cat01, value
        FROM e_stat.census.census_small_area_age
        WHERE LENGTH(area) IN (9, 11)
          AND (cat01 BETWEEN '0220' AND '0360' OR cat01 BETWEEN '0420' AND '0560' OR cat01 IN ('0400', '0600'))
    """,
    "future_population": """
        SELECT city_code, year, sex_code, age_from, population
        FROM ipss.regional_projection.population
        WHERE area_level <> 'prefecture'
    """,
}


def download_sources(storage: str = queria.DEFAULT_STORAGE) -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    # ビルドの読み出しは queria-build を名乗る (profiles.yml の custom_user_agent と同じ理由)
    con = queria.connect(storage, user_agent=os.environ.get("QUERIA_USER_AGENT") or None)
    con.execute("INSTALL spatial; LOAD spatial")
    for name, query in QUERIES.items():
        output = OUTPUT_DIR / f"{name}.parquet"
        con.execute(f"COPY ({query}) TO '{output}' (FORMAT parquet, COMPRESSION zstd)")
        rows = con.sql(f"SELECT count(*) FROM '{output}'").fetchone()[0]
        logger.info("e_stat: %s %d rows", name, rows)
        if rows == 0:
            raise RuntimeError(f"e_stat の {name} が空")
