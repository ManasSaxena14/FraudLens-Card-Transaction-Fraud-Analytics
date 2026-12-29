"""Write the aggregated tables to a Tableau Hyper extract.

Run after pipeline.py:  python src/export_extract.py
"""
from pathlib import Path

import duckdb
from tableauhyperapi import (Connection, CreateMode, HyperProcess, Inserter, SchemaName,
                             SqlType, TableDefinition, TableName, Telemetry)

ROOT = Path(__file__).resolve().parents[1]
DB = ROOT / "data" / "processed" / "fraudlens.duckdb"
TARGET = ROOT / "data" / "processed" / "fraudlens.hyper"

TYPES = {"VARCHAR": SqlType.text(), "DATE": SqlType.date(), "DOUBLE": SqlType.double(),
         "BIGINT": SqlType.big_int(), "HUGEINT": SqlType.big_int()}


def main() -> None:
    source = duckdb.connect(str(DB), read_only=True)
    with HyperProcess(telemetry=Telemetry.DO_NOT_SEND_USAGE_DATA_TO_TABLEAU) as hyper:
        with Connection(hyper.endpoint, TARGET, CreateMode.CREATE_AND_REPLACE) as target:
            target.catalog.create_schema(SchemaName("Extract"))
            for table in ["fraud_cube", "merchant_risk", "behaviour", "rule_performance"]:
                schema = source.execute(f"describe {table}").fetchall()
                casts = ", ".join(f'"{c}"::bigint as "{c}"' if t == "HUGEINT" else f'"{c}"'
                                  for c, t, *_ in schema)
                definition = TableDefinition(
                    TableName("Extract", table),
                    [TableDefinition.Column(c, TYPES[t]) for c, t, *_ in schema])
                target.catalog.create_table(definition)
                with Inserter(target, definition) as inserter:
                    cursor = source.execute(f"select {casts} from {table}")
                    while batch := cursor.fetchmany(50_000):
                        inserter.add_rows(batch)
                    inserter.execute()
                print(f"exported {table}")


if __name__ == "__main__":
    main()
