"""Build one MySQL import file from the current scripts and the 100k archive."""
import argparse
from pathlib import Path
import sys

SQL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SQL.parent / "05_Data"))
from load_dataset import load_inserts, manifest_for


class Script:
    def __init__(self, stream):
        self.send = stream.write

    def include(self, path):
        source = path.relative_to(SQL).as_posix()
        self.send(f"\n-- {source}\n".encode())
        self.send(path.read_text(encoding="utf-8-sig").rstrip().encode() + b"\n")


def build(output):
    folder, manifest = manifest_for("100k")
    tables = manifest["tables"]
    if len(tables) != 32 or tables["charging_sessions"]["rows"] != 100000:
        raise ValueError("Expected the 100k reference tier")
    # Exclusive creation protects previous exports, even if the build fails.
    with output.open("xb") as stream:
        script = Script(stream)
        script.send(b"""-- VoltGrid | FETH AYOUB and SOYKOT AFRAJUR RAHMAN
-- Fresh dedicated MySQL 8 instance only. Run as administrator in batch mode.
-- Creates voltgrid and locked vg55_ accounts and roles. Stop on the first error.
SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;
SET SESSION time_zone = '+00:00';
SET SESSION foreign_key_checks = 1;
SET SESSION unique_checks = 1;
SET SESSION sql_mode = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
""")
        script.include(SQL / "01_Database/001_create_database.sql")
        script.send(b"USE voltgrid;\n")
        for directory, count in (("02_Tables", 32), ("04_Stored_Procedures", 10)):
            files = sorted((SQL / directory).glob("*.sql"))
            if len(files) != count:
                raise ValueError(f"Unexpected script count in {directory}")
            for file in files:
                script.include(file)
        for prefix in ("010", "020", "030", "040", "065", "075"):
            file, = (SQL / "07_Security").glob(prefix + "_*.sql")
            script.include(file)
        updates, deletes = sorted((SQL / "05_Triggers").glob("*.sql"))
        script.include(updates)
        script.include(deletes)
        script.send(b"\nSTART TRANSACTION;\n")
        load_inserts(script, folder, manifest)
        script.send(b"COMMIT;\n")
        script.include(SQL / "11_Performance/02_retain_daily_meter_index.sql")
        script.include(SQL / "11_Performance/demo.sql")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    build(parser.parse_args().output)
