"""Export the sales catalog from the main debug app without account data."""

import argparse
from contextlib import closing
from datetime import datetime, timezone
import json
import sqlite3
import subprocess
import tempfile
from pathlib import Path


def export_catalog(adb: str, output: Path) -> None:
    snapshot = subprocess.run(
        [adb, "exec-out", "run-as", "ir.sam.khesht.khesht", "cat", "app_flutter/db.sqlite"],
        check=True,
        stdout=subprocess.PIPE,
    ).stdout
    with tempfile.TemporaryDirectory(prefix="marketer-catalog-") as directory:
        database = Path(directory) / "catalog-source.sqlite"
        database.write_bytes(snapshot)
        with closing(sqlite3.connect(f"{database.as_uri()}?mode=ro", uri=True)) as connection:
            connection.row_factory = sqlite3.Row
            if connection.execute("PRAGMA integrity_check").fetchone()[0] != "ok":
                raise RuntimeError("Database snapshot is inconsistent")
            columns = {
                "factory": ["uuid", "name", "is_active"],
                "category": ["uuid", "factory_uuid", "name", "is_active"],
                "color": ["uuid", "name"],
                "category_color": ["uuid", "category_uuid", "color_uuid"],
                "ware": [
                    "uuid", "name", "category_uuid", "unit", "unit_weight",
                    "number_per_pack", "number_per_meter", "sale_price",
                    "length", "width", "thickness", "is_service", "is_active", "updated_at",
                ],
            }
            ware_columns = {row[1] for row in connection.execute('PRAGMA table_info(ware)')}
            if 'sale_price_updated_at' in ware_columns:
                columns['ware'].append('sale_price_updated_at')
            catalog = {
                table: [dict(row) for row in connection.execute(
                    f"SELECT {','.join(fields)} FROM {table} WHERE sync_status != 'deleted'"
                )]
                for table, fields in columns.items()
            }
            for row in catalog['ware']:
                for field in ('updated_at', 'sale_price_updated_at'):
                    value = row.get(field)
                    if isinstance(value, (int, float)):
                        row[field] = datetime.fromtimestamp(value, tz=timezone.utc).isoformat()
            catalog['warehouse_stock'] = [dict(row) for row in connection.execute('''
                SELECT wh.uuid AS warehouse_uuid, wh.name AS warehouse_name,
                       sd.ware_uuid, sd.color_uuid, SUM(sd.qty * sd.ware_house_type) AS qty
                FROM submit_detail sd JOIN ware_house wh ON wh.uuid = sd.ware_house_uuid
                LEFT JOIN submit s ON s.uuid = sd.submit_uuid
                WHERE sd.sync_status != 'deleted' AND wh.sync_status != 'deleted'
                  AND (sd.submit_uuid IS NULL OR (s.is_temp = 0 AND s.sync_status != 'deleted'))
                GROUP BY wh.uuid, sd.ware_uuid, sd.color_uuid
                HAVING SUM(sd.qty * sd.ware_house_type) > 0
            ''')]
    factory_ids = {row["uuid"] for row in catalog["factory"]}
    catalog["category"] = [row for row in catalog["category"] if row["factory_uuid"] in factory_ids]
    category_ids = {row["uuid"] for row in catalog["category"]}
    color_ids = {row["uuid"] for row in catalog["color"]}
    catalog["category_color"] = [row for row in catalog["category_color"]
                                 if row["category_uuid"] in category_ids and row["color_uuid"] in color_ids]
    catalog["ware"] = [row for row in catalog["ware"] if row["category_uuid"] in category_ids]
    ware_ids = {row['uuid'] for row in catalog['ware']}
    catalog['warehouse_stock'] = [row for row in catalog['warehouse_stock'] if row['ware_uuid'] in ware_ids and row['color_uuid'] in color_ids]
    if not catalog["ware"]:
        raise RuntimeError("Catalog contains no products")
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(catalog, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({table: len(rows) for table, rows in catalog.items()}))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--adb", required=True)
    parser.add_argument("--output", type=Path, default=Path("assets/marketer_catalog.json"))
    arguments = parser.parse_args()
    export_catalog(arguments.adb, arguments.output.resolve())
