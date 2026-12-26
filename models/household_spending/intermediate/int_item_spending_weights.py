"""市区町村の品目別の支出を、家計調査の 52 都市の支出から求めるときの重み。1 行が 1 つの市区町村 × 都市。

市区町村の「全国平均との差」 = Σ_都市 重み × 都市の「全国平均との差」。

重みはガウス過程回帰で決める。似ているとみなすのは、近い都市と、所得・65歳以上の割合が近い都市。
どの品目にも同じ重みを使うので、品目を足した値は上の分類の値に一致する。
"""

import numpy as np
import pyarrow as pa

# 2015〜2020 年の支出で、都市を 1 つずつ隠して当てたときの誤差が最も小さい値
DISTANCE_KM = 3200
FEATURE = 0.025
NOISE = 0.1


def distance(a, b):
    """緯度 35 度での平面の距離 (km)。"""
    return np.sqrt((((a[:, None] - b[None]) * np.array([91.0, 111.0])) ** 2).sum(axis=-1))


def model(dbt, session):
    dbt.config(materialized="table")
    rows = dbt.ref("int_city_spending_features").order("city_code").fetchnumpy()
    surveyed = dbt.ref("stg_item_spending").filter("survey_city_code <> '00000'").project("survey_city_code").distinct().fetchnumpy()
    codes = np.asarray(rows["city_code"], dtype=str)
    is_survey = np.isin(codes, np.asarray(surveyed["survey_city_code"], dtype=str))
    is_target = codes != "13100"

    point = np.c_[rows["longitude"], rows["latitude"]].astype(float)
    feature = np.c_[rows["log_income"], rows["share_65_and_over"]].astype(float)
    known = feature[is_survey]
    # 都市の範囲より外の所得・年齢構成は、範囲の端の値にする
    scaled = (np.clip(feature, known.min(axis=0), known.max(axis=0)) - known.mean(axis=0)) / known.std(axis=0)

    def kernel(a, b):
        return np.exp(-distance(point[a], point[b]) / DISTANCE_KM) + FEATURE * scaled[a] @ scaled[b].T

    weight = np.linalg.solve(kernel(is_survey, is_survey) + NOISE * np.eye(is_survey.sum()), kernel(is_survey, is_target)).T
    return pa.table({
        "city_code": np.repeat(codes[is_target], is_survey.sum()),
        "survey_city_code": np.tile(codes[is_survey], is_target.sum()),
        "weight": weight.ravel(),
    })
