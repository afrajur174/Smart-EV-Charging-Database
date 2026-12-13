"""Check the saved query results and recalculate medians without a database."""
import csv
from collections import defaultdict
from hashlib import sha256
import json
from pathlib import Path
from statistics import median
import sys

SQL = Path(__file__).resolve().parent
RESULTS = SQL.parent / "07_Performance_Results"
QUERIES = SQL / "09_Queries"
sys.path.insert(0, str(QUERIES))
from run_analytics import source


def require(ok, description):
    if not ok:
        raise ValueError(description)


def rows(path):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def check_queries():
    evidence = QUERIES / "evidence"
    records = json.loads((evidence / "analytics_results.json").read_text(encoding="utf8"))["records"]
    catalog = json.loads((QUERIES / "analytics_catalog.json").read_text(encoding="utf8"))
    ids = {f"VG07-{i:02}" for i in range(1, 41)}
    for entries in (records, catalog):
        require(len(entries) == 40 and {r["id"] for r in entries} == ids, "Query IDs differ")
    for record in records:
        key = record["id"]
        sql = source(key).encode()
        raw = (evidence / "outputs" / (key + ".tsv")).read_bytes().replace(b"\r\n", b"\n")
        require(sha256(sql).hexdigest() == record["sql_sha256"], f"{key} SQL changed")
        require(sha256(raw).hexdigest() == record["output_sha256"], f"{key} output changed")
        require(len(raw.splitlines()) == record["row_count"] + 1, f"{key} row count")
        entry = next(r for r in catalog if r["id"] == key)
        require(all(record[k] == entry[k] for k in ("title", "category", "reference", "check", "description")),
                f"{key} catalog differs")


def measurements(files):
    groups = defaultdict(list)
    hashes = defaultdict(set)
    for file in files:
        for row in rows(file):
            key = row["tier"], row["comparison"], row["workload"]
            groups[key + (row["variant"],)].append(row)
            hashes[key].add((row["result_sha256"], row["rows"]))
    for key, values in hashes.items():
        require(len(values) == 1, f"{key} results differ")
    for key, sample in groups.items():
        require(sorted(int(r["round"]) for r in sample) == list(range(1, 31)), f"{key} rounds")
    return {key: median(float(r["server_ms"]) for r in sample) for key, sample in groups.items()}


def check_timings():
    perf = SQL / "11_Performance"
    files = sorted(RESULTS.rglob("raw_timings.csv")) + [perf / "windows_raw.csv"]
    medians = measurements(files)
    require(len(medians) == 30 + 72 + 2 + 6, "Unexpected number of timing groups")

    def compare(key, recorded):
        actual = medians.pop(key)
        require(abs(actual - float(recorded)) < 0.000002, f"{key} median differs")
        return actual

    for row in rows(RESULTS / "baseline_across_tiers.csv"):
        compare((row["tier"], "B0", row["workload"], "B0"), row["server_median_ms"])
    for row in rows(RESULTS / "optimization_across_tiers.csv"):
        key = row["tier"], row["comparison"], row["workload"]
        before = compare(key + ("control",), row["server_control_ms"])
        after = compare(key + ("candidate",), row["server_candidate_ms"])
        require(abs(100 * (1 - after / before) - float(row["median_improvement_pct"])) < 0.001,
                f"{key} percentage differs")
    for row in rows(RESULTS / "optimization/100k/I01-write-probe/summary.csv"):
        compare(("100k", "I01", "INSERT_5000", row["variant"]), row["server_median_ms"])
    for row in rows(perf / "windows.csv"):
        key = "100k", f"{int(row['days']):02}d", "W05"
        for variant in ("control", "candidate"):
            compare(key + (variant,), row[variant + "_ms"])
    require(not medians, "Unmatched measurements")


if __name__ == "__main__":
    check_queries()
    check_timings()
    print("Verified 40 queries and outputs, 110 medians and 36 paired comparisons.")
