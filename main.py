"""人口の推計データセットのビルド。

元は Queria の公開データセット（e_stat・ipss）で、取得はしない。dbt だけを回す
(daytime・household_income・household_savings・household_spending・future_population・current_population)。
"""

import logging
import os
import re
from pathlib import Path
from urllib.request import Request, urlopen

from dbt.cli.main import dbtRunner

# dbt を読み込むとルートロガーが先に設定されるので、force で上書きする
logging.basicConfig(level=logging.INFO, format="%(message)s", force=True)


UPSTREAM = re.compile(r"(https://data\.queria\.io/datasets/queria/\w+/)\{\{ env_var\('(\w+)'")


def published_version(repository):
    """公開中のバージョンのフォルダ (versions/<ID>/)。"""
    request = Request(f"{repository}refs/heads/main", headers={"User-Agent": os.environ.get("QUERIA_USER_AGENT") or "queria-build"})
    with urlopen(request, timeout=60) as response:
        return f"versions/{response.read().decode().strip()}/"


def main():
    # 読むバージョンを始めに固定し、途中で上流が公開し直されても同じものを読む
    os.environ.update({name: published_version(url) for url, name in UPSTREAM.findall(Path("profiles.yml").read_text())})
    dbt = dbtRunner()
    for args in (["deps"], ["build"], ["docs", "generate"]):
        if not dbt.invoke(args).success:
            raise SystemExit(f"dbt {args[0]} failed")


if __name__ == "__main__":
    main()
