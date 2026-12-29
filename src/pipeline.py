"""Build the analysis database and export the tables used by Tableau.

Run from the repository root:  python src/pipeline.py
"""
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "data" / "processed"
EXPORTS = ["fraud_cube", "merchant_risk", "behaviour", "rule_performance"]


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    con = duckdb.connect(str(OUT / "fraudlens.duckdb"))
    for script in sorted((ROOT / "sql").glob("*.sql")):
        print(f"running {script.name}")
        con.execute(script.read_text())
    for table in EXPORTS:
        con.execute(f"copy {table} to '{OUT / table}.csv' (header)")

    rows, ids, frauds = con.execute(
        "select count(*), count(distinct txn_id), sum(is_fraud) from transactions"
    ).fetchone()
    assert rows == ids, "duplicate transaction ids"
    cube_rows, cube_frauds = con.execute("select sum(txns), sum(fraud_txns) from fraud_cube").fetchone()
    assert (cube_rows, cube_frauds) == (rows, frauds), "cube does not reconcile"
    print(f"{rows:,} transactions, {frauds:,} fraudulent")


if __name__ == "__main__":
    import os

    os.chdir(ROOT)
    main()
