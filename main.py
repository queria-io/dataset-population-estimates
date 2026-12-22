"""人口の推計データセットのビルド。

元は Queria の公開データセット（e_stat・ipss）で、取得はしない。dbt だけを回す
(daytime・household_income・household_spending・future_population・current_population)。
"""

import logging

from dbt.cli.main import dbtRunner

# dbt を読み込むとルートロガーが先に設定されるので、force で上書きする
logging.basicConfig(level=logging.INFO, format="%(message)s", force=True)


def main():
    dbt = dbtRunner()
    for args in (["deps"], ["build"], ["docs", "generate"]):
        if not dbt.invoke(args).success:
            raise SystemExit(f"dbt {args[0]} failed")


if __name__ == "__main__":
    main()
