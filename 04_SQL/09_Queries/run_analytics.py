"""Execute and independently validate the VoltGrid read-only analytical catalog."""

import argparse
from datetime import datetime, timezone
from decimal import Decimal
from hashlib import sha256
import json
from pathlib import Path
import re
import shutil
import sys
import time

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "05_Data"))
from load_dataset import IDENTITY, TARGET, Session, SCHEMA, rows_now

ANALYTICS = HERE / "analytics"
CATALOG = HERE / "analytics_catalog.json"
# The benchmark compares fresh runs with the checked-in reference results.
EVIDENCE = HERE / "evidence"
SNAPSHOT = ROOT / "05_Data" / "generated" / "100k" / "load_commit.json"
INVENTORY = """SELECT COUNT(DISTINCT TABLE_NAME, INDEX_NAME),
               SUM(TABLE_NAME='charging_sessions' AND INDEX_NAME='ix_vg09_sessions_initiated'
                   AND SEQ_IN_INDEX=1 AND COLUMN_NAME='initiated_at' AND IS_VISIBLE='YES')
               FROM information_schema.STATISTICS WHERE TABLE_SCHEMA='voltgrid';"""


def digest(data):
    return sha256(data).hexdigest()


def source(label):
    path = ANALYTICS / (label + ".sql")
    sql = "\n".join(line for line in path.read_text(encoding="utf-8").splitlines() if not line.startswith("--")).strip()
    if not re.match(r"^(SELECT|WITH)\b", sql, re.I) or sql.count(";") != 1 or not sql.endswith(";"):
        raise ValueError(f"Expected one read-only statement in {path}")
    return sql


def columns(row):
    return row.split("\t")


def sql_tables(sql):
    return sorted({name for name in re.findall(r"\b(?:FROM|JOIN)\s+(\w+)", sql, re.I) if name in SCHEMA})


def station_activity(session):
    query = """SELECT st.region_id,st.station_code,COUNT(s.session_id) n
               FROM stations st LEFT JOIN charging_ports p ON p.station_id=st.station_id
               LEFT JOIN charging_sessions s ON s.port_id=p.port_id
               GROUP BY st.region_id,st.station_code;"""
    return [tuple(columns(row)) for row in session.query(query)]


def special(label, result, session):
    if label == "VG07-35":
        from collections import Counter
        stations = dict(columns(row) for row in session.query("SELECT station_id,station_code FROM stations"))
        ports = dict(columns(row) for row in session.query("SELECT port_id,station_id FROM charging_ports"))
        faults = session.query("SELECT station_id,port_id FROM fault_events WHERE detected_class='critical'")
        totals = Counter(stations[port_site if site == 'NULL' else site]
                         for site,port in map(columns,faults) for port_site in [ports.get(port)])
        expected = {(code, str(count)) for code,count in totals.items() if count >= 5}
    else:
        activity = station_activity(session)
        groups = {}
        for region, code, count in activity:
            groups.setdefault(region, []).append((code, int(count)))
        expected = set()
        for region, sites in groups.items():
            levels = sorted({count for _, count in sites}, reverse=True)
            volume = sum(count for _, count in sites)
            for code, count in sites:
                if label == "VG07-20" and levels.index(count) < 5:
                    expected.add((region, code, str(count), str(levels.index(count) + 1)))
                if label == "VG07-39" and count * len(sites) > volume:
                    expected.add((region, code, str(count)))
    observed = {tuple(columns(row)) for row in result}
    if expected != observed or len(result) != len(observed):
        raise ValueError(f"Regional or station partition mismatch in {label}")
    return {"method": "independent grouped source totals and Python threshold/rank", "expected": len(expected), "observed": len(result)}


def validate(spec, header, result, session):
    label = spec["id"]
    kind, _, field = spec["check"].partition(":")
    data = [dict(zip(header, columns(row), strict=True)) for row in result]
    if kind == "bounds":
        return special(label, result, session)
    expected, = session.query(spec["reference"])
    if kind == "rows":
        actual = len(data)
    elif kind == "sum":
        actual = sum(Decimal(row[field]) for row in data)
    elif kind == "last":
        actual = Decimal(data[-1][field])
    elif kind == "metric":
        row, = data
        actual = Decimal(row[field])
    else:
        raise ValueError(f"Unexpected validation type {kind}")
    if Decimal(actual) != Decimal(expected):
        raise ValueError(f"{label} {spec['check']} actual {actual}, independent expected {expected}")
    if label == "VG07-13":
        for group in data:
            state = group["booking_state"]
            required = int(group["requests"]) if state == "fulfilled" else 0
            linked = int(group["linked"])
            if linked != required:
                raise ValueError(f"{state} reservations have {linked} session links, expected {required}")
    if label == "VG07-36" and any(row["previous_sessions"] != previous["sessions"] for previous, row in zip(data, data[1:])):
        raise ValueError("Monthly comparison shifted out of sequence")
    if label == "VG07-37" and sorted((int(v) for v in row.values()), reverse=True) != [int(v) for v in row.values()]:
        raise ValueError("Unexpected ordering in the charging-to-cash funnel")
    if label == "VG07-38" and any(row["audit_events"] != row["linked_receipts"] for row in data):
        raise ValueError("One or more audit groups have missing synthetic receipts")
    return {"method": spec["check"], "expected": str(expected), "observed": str(actual)}


def write_catalog(records, destination):
    out = ["# VoltGrid analytical query catalog", "",
           "All queries use the trusted developer CLI against the committed 100k synthetic reference tier. "
           "Timestamps in stored fields are UTC. Calendar groups marked local use China Standard Time. "
           "Each result has a complete TSV and a representative sample below. [Run evidence](evidence/analytics_results.json)", ""]
    current = None
    for row in records:
        if current != row["category"]:
            current = row["category"]
            out.extend([f"## {current}", ""])
        title = row["title"]
        label = row["id"]
        columns_ = row["columns"]
        check = row["validation"]
        out.extend([
            f"### {label} {title}", "",
            row["description"], "",
            f"Tables used include {', '.join(row['tables'])}. "
            f"The query returned {row['row_count']:,} rows. The {check['method']} check reconciled "
            f"observed {check['observed']} with expected {check['expected']}. "
            f"[SQL](analytics/{label}.sql) [Complete result](evidence/outputs/{label}.tsv)", "",
            "| " + " | ".join(columns_) + " |",
            "| " + " | ".join("---" for _ in columns_) + " |",
        ])
        for sample in row["sample"]:
            out.append("| " + " | ".join(str(value).replace("|", r"\|") for value in sample) + " |")
        out.append("")
    (destination / "ANALYTICAL_QUERY_CATALOG.md").write_text("\n".join(out), encoding="utf-8")


def reference_counts():
    if not SNAPSHOT.is_file():
        raise RuntimeError(
            "Missing 100k load record. Complete both pilot rollbacks and the 100k commit "
            "as described in 05_Data/README.md before running analytics."
        )
    record = json.loads(SNAPSHOT.read_text(encoding="utf-8"))
    counts = record.get("after_counts")
    if (record.get("status") != "PASS" or record.get("mode") != "commit"
            or record.get("tier") != "100k" or not isinstance(counts, dict)
            or set(counts) != set(SCHEMA) or counts != record.get("counts")):
        raise RuntimeError("Expected a successful 100k commit with matching counts for all 32 tables.")
    manifest = SNAPSHOT.with_name("manifest.json")
    if not manifest.is_file() or digest(manifest.read_bytes()) != record.get("manifest_sha256"):
        raise RuntimeError("The 100k manifest is missing or differs from the committed load.")
    return counts


def run(destination=HERE):
    specs = json.loads(CATALOG.read_text(encoding="utf-8"))
    prior = reference_counts()
    if rows_now() != prior:
        raise RuntimeError("Live reference counts differ from the verified synthetic load.")
    if destination != HERE:
        destination.mkdir(parents=True, exist_ok=False)
        shutil.copytree(ANALYTICS, destination / "analytics")
    evidence = destination / "evidence"
    outputs = evidence / "outputs"
    outputs.mkdir(parents=True, exist_ok=True)
    session = Session()
    records = []
    failures = {}
    try:
        index_state = session.query(INVENTORY)
        if session.query(IDENTITY) != [TARGET] or index_state not in (["77\t0"], ["78\t1"]):
            raise RuntimeError("VoltGrid connection or integrity index baseline differs.")
        session.query("SET SESSION time_zone='+00:00'; START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;")
        for spec in specs:
            label = spec["id"]
            try:
                sql = source(label)
                started = time.perf_counter()
                header, *rows = query_with_header(sql)
                execution_seconds = time.perf_counter() - started
                fields = columns(header)
                check = validate(spec, fields, rows, session)
                payload = ("\n".join((header, *rows)) + "\n").encode("utf-8")
                (outputs / (label + ".tsv")).write_bytes(payload)
                records.append({**spec, "tables": sql_tables(sql), "columns": fields,
                                "row_count": len(rows), "sample": [columns(row) for row in rows[:3]],
                                "output_sha256": digest(payload), "sql_sha256": digest(sql.encode("utf-8")),
                                "execution_seconds": round(execution_seconds, 6), "validation": check})
                print(f"{label} PASS ({len(rows)} rows)", flush=True)
            except (ValueError, RuntimeError) as exc:
                failures[label] = str(exc)
                print(f"{label} FAIL {exc}", flush=True)
        session.query("ROLLBACK")
        if session.query(INVENTORY) != index_state:
            raise RuntimeError("Integrity index inventory changed.")
    finally:
        code = session.close()
    after = rows_now()
    if code or session.errors or after != prior:
        raise RuntimeError(f"Verification session or retained counts differ: {code} {session.errors}")
    result = dict(status="PASS" if not failures else "FAIL", failures=failures, records=records,
                  generated_utc=datetime.now(timezone.utc).isoformat(), retained_counts=after)
    (evidence / "analytics_results.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    if not failures:
        write_catalog(records, destination)
    return int(bool(failures))


def query_with_header(sql):
    # Each audited result runs in a read-only CLI batch with native column labels.
    from load_dataset import client_args, client_env
    import subprocess
    args = [flag for flag in client_args() if flag != "--skip-column-names"]
    guarded = "SET SESSION time_zone='+00:00'; START TRANSACTION READ ONLY;\n" + sql + "\nROLLBACK;"
    run = subprocess.run(args, input=guarded.encode("utf-8"), capture_output=True,
                         timeout=180, cwd=ROOT, env=client_env(), check=False)
    if run.returncode or run.stderr or not run.stdout:
        raise RuntimeError(f"Native query exit {run.returncode}: {run.stderr.decode('utf-8',errors='replace')}")
    return run.stdout.decode("utf-8").splitlines()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, help="New directory for a separate copy of the SQL, results and catalog.")
    args = parser.parse_args()
    if args.output is not None and args.output.exists():
        parser.error("--output must name a new directory")
    sys.exit(run(args.output or HERE))
