"""人口の推計データセットのパイプライン。

1. sources: 推計の元になる公表値を e_stat・nlftp から取り出す
2. dbt: dbt ビルド (daytime・household_income・household_spending・future_population)
"""

import logging

from dbt.cli.main import dbtRunner

from pipelines.sources import download_sources

logging.basicConfig(level=logging.INFO, format="%(message)s")
logger = logging.getLogger("pipelines")


def dbt_build():
    dbt = dbtRunner()
    for command in (["deps"], ["build"], ["docs", "generate"]):
        result = dbt.invoke(command)
        if not result.success:
            raise SystemExit(f"dbt {' '.join(command)} failed")


def main():
    logger.info("1/2: sources (e_stat・nlftp の公表値)")
    download_sources()

    logger.info("2/2: dbt build")
    dbt_build()


if __name__ == "__main__":
    main()
