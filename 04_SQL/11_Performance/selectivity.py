"""Does the time index still help when the W05 date range grows?"""

import argparse
from datetime import datetime, timedelta, timezone
from pathlib import Path

from benchmark import (
    RAW_FIELDS, Session, check_expected_tier, csv_out, dump, ensure, grab_inventory,
    identity, query_for, result_hash, summarize,
)
from optimize import measure_pair, metadata_keys

INDEX = "ix_vg09_sessions_initiated"
# Midnight on June 15 in the local UTC+8 calendar.
START = datetime(2025, 6, 14, 16)


def queries(days):
    sql = query_for("W05")
    first_day = f"c.initiated_at >= '{START}' AND c.initiated_at < '{START + timedelta(days=1)}'"
    source = "FROM charging_sessions c JOIN"
    ensure(sql.count(first_day) == sql.count(source) == 1, "W05 changed. Check its dates and alias.")
    window = f"c.initiated_at >= '{START}' AND c.initiated_at < '{START + timedelta(days=days)}'"
    candidate = sql.replace(first_day, window)
    # Leave the index in place so both plans read the same table and snapshot.
    control = candidate.replace(source, f"FROM charging_sessions c IGNORE INDEX ({INDEX}) JOIN")
    return control, candidate, f"SELECT COUNT(*) FROM charging_sessions c WHERE {window}"


def run(session, output):
    identity(session, "100k")
    keys = metadata_keys(grab_inventory(session))
    index = keys.get(("charging_sessions", INDEX), [])
    ensure(len(keys) == 78 and len(index) == 1 and index[0][4] == "initiated_at"
           and index[0][-1] == "YES", "Expected the deployed, visible W05 index.")
    session.query("START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY")
    total = check_expected_tier(session, "100k")["exact_counts"]["charging_sessions"]
    observations, timings = [], []
    for days in (1, 7, 30):
        control, candidate, count = queries(days)
        matched = int(session.query(count)[0])
        rows = session.query(control)
        expected = {"result_rows": len(rows), "result_sha256": result_hash(rows)}
        label = f"{days:02d}d"
        pair = measure_pair(session, "100k", label, "W05", control, candidate,
                            expected, output / label, index_trial=False)
        timings.extend(pair)
        medians = {r["variant"]: r["server_median_ms"] for r in summarize(pair)}
        plan = (output / label / "plans/W05.candidate.analyze.txt").read_text(encoding="utf-8")
        observations.append(dict(
            days=days, sessions=matched, share_pct=round(100 * matched / total, 3),
            index_used=INDEX in plan, control_ms=medians["control"], candidate_ms=medians["candidate"],
            reduction_pct=round(100 * (1 - medians["candidate"] / medians["control"]), 2),
            **expected,
        ))
    session.query("ROLLBACK")
    csv_out(output / "raw_timings.csv", RAW_FIELDS, timings)
    csv_out(output / "windows.csv", observations[0].keys(), observations)
    return len(timings)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", required=True, type=Path, help="New directory for the measurements")
    output = parser.parse_args().output
    output.mkdir(parents=True, exist_ok=False)
    session = Session()
    try:
        measured = run(session, output)
        version = session.query("SELECT VERSION()")[0]
    finally:
        code = session.close()
    ensure(not code and not session.errors, "The MySQL client reported an error.")
    dump(output / "status.json", dict(status="PASS", mysql=version, measurements=measured,
                                     finished_utc=datetime.now(timezone.utc).isoformat()))
    print((output / "windows.csv").read_text(encoding="utf-8"))


if __name__ == "__main__":
    main()
