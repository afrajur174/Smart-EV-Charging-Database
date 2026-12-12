"""Reconcile the reference schema and evidence after the performance trials."""

import csv
from datetime import datetime, timezone
from hashlib import sha256
import json
import os
from pathlib import Path
import re

from benchmark import ROOT, RESULTS, SCHEMA, Session, ensure, grab_inventory, identity, quote, relative_counts
from load_dataset import require_ok

IMPLEMENTATION = ROOT/"04_SQL/12_Export/FINAL_IMPLEMENTATION_MANIFEST.json"
EXPECTED_CHECKS = {
    "ck_reservations_terminal", "ck_fault_events_clearance", "ck_charging_sessions_charging_times",
    "ck_charging_sessions_fault_state", "ck_charging_sessions_precharge", "ck_charging_sessions_terminal",
    "ck_payments_outcome_code", "ck_payments_resolution",
}


def rows(path):
    with path.open(newline="",encoding="utf-8") as source:
        return list(csv.DictReader(source))


def hash_text(text):
    return sha256(text.encode("utf-8")).hexdigest()


def checked_ddl(impl):
    """Read either the original deployment or an explicitly selected full test run."""
    run = os.environ.get("VOLTGRID_SCHEMA_RUN")
    folder = Path(run) if run else ROOT / impl["verification_folder"]
    if not folder.is_dir():
        raise RuntimeError("Missing DDL evidence. Set VOLTGRID_SCHEMA_RUN to a full schema test folder.")

    def ddl(stage):
        data = (folder / f"{stage}-show-create-tables.txt").read_bytes()
        return data.replace(b"\r\r\n", b"\r\n").decode("utf-8")

    original = ddl("after")
    if not run:
        ensure(hash_text(original) == impl["table_definition_sha256"], "The historical DDL snapshot does not match.")
        return original, "historical"

    summary = json.loads((folder / "summary.json").read_text(encoding="utf-8"))
    ensure(summary["unchanged"] and not summary["error"] and summary["results"] == {"PASS": 647}
           and summary["prepared"] == summary["executed"] == summary["selected"] == 647,
           "A successful full schema test run is required.")
    ensure(ddl("before") == original, "DDL changed during the schema tests.")
    for stage in ("before", "after"):
        state = json.loads((folder / f"{stage}-state.json").read_text(encoding="utf-8"))
        ensure(state["show_create_sha256"] == hash_text(original)
               and state["counts"] == dict.fromkeys(SCHEMA, 0), "Invalid empty-schema evidence.")
    return original, "local_full_test"


def checked_template(impl):
    location = os.environ.get("VOLTGRID_TEMPLATE")
    paths = [Path(location)] if location else list(ROOT.glob("*.doc"))
    ensure(len(paths) == 1 and paths[0].is_file(), "Set VOLTGRID_TEMPLATE to the original course .doc.")
    digest = sha256(paths[0].read_bytes()).hexdigest()
    ensure(digest == impl["course_template_sha256"], "Original university template hash differs.")
    return digest


def predicates(original, live, session):
    baseline = original.splitlines()
    current = live.splitlines()
    ensure(len(baseline)==len(current),"Unexpected DDL line count.")
    table=None
    evidence={}
    for old,new in zip(baseline,current,strict=True):
        definition = re.match(r"(\w+)\tCREATE TABLE",new)
        if definition:
            table=definition[1]
        if old==new:
            continue
        match = re.match(r" +CONSTRAINT .(\w+). CHECK (.+?),?$",new)
        ensure(match and table in SCHEMA and new.isascii()
               and new.replace("_ascii'","_utf8mb4'")==old,
               f"Unexpected physical definition change in {table}.")
        name,expr=match.groups()
        prior=expr.replace("_ascii'","_utf8mb4'")
        count,failed=session.query(f"SELECT COUNT(*),SUM(NOT(({prior}) <=> ({expr}))) FROM {quote(table)}")[0].split("\t")
        ensure(failed=="0",f"CHECK introduction changes results for {name}.")
        evidence[name]={"table":table,"rows_compared":int(count),"rows_with_changed_truth_value":int(failed)}
    ensure(set(evidence)<=EXPECTED_CHECKS,"Unexpected literal introducer changes.")
    return evidence


def main():
    impl=json.loads(IMPLEMENTATION.read_text(encoding="utf-8"))
    initial,source=checked_ddl(impl)
    live=require_ok("\n".join(f"SHOW CREATE TABLE {quote('voltgrid')}.{quote(t)};" for t in SCHEMA))
    control=RESULTS/"baseline/100k"
    baseline=json.loads((control/"inventory.json").read_text(encoding="utf-8"))
    ensure(json.loads((control/"status.json").read_text())["status"]=="PASS","Baseline did not pass.")
    ensure(len(rows(control/"raw_timings.csv"))==300,"Baseline timing count differs.")
    ensure(len(list((control/"plans").glob("*.txt")))==20,"Baseline plan count differs.")
    groups={}
    for timing_file in (RESULTS/"optimization/100k").glob("*/raw_timings.csv"):
        if timing_file.parent.name.endswith("-write-probe"):
            continue
        for row in rows(timing_file):
            key=tuple(row[c] for c in ("comparison","workload","variant"))
            groups[key]=groups.get(key,0)+1
            expected=baseline["workloads"][row["workload"]]
            ensure(row["result_sha256"]==expected["result_sha256"] and int(row["rows"])==expected["result_rows"],
                   "One timing sample had a different business result.")
    ensure(len(groups)==24 and all(n==30 for n in groups.values()),"Paired read trial counts differ.")
    analytics=json.loads((ROOT/"04_SQL/09_Queries/evidence/analytics_results.json").read_text(encoding="utf-8"))
    ensure(analytics["status"]=="PASS" and len(analytics["records"])==40,"Analytics results did not pass.")
    session=Session()
    try:
        identity(session,"100k")
        session.query("START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY")
        actual=relative_counts(session)
        ensure(actual==baseline["exact_counts"],"The exact retained table counts changed.")
        ensure(grab_inventory(session)["indexes"]==baseline["indexes"],"The 77 index definitions changed.")
        checks=predicates(initial,live,session)
        verified=session.query("""SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
            WHERE CONSTRAINT_SCHEMA='voltgrid' AND CONSTRAINT_TYPE='CHECK' AND ENFORCED='YES'""")
        ensure(verified==["176"],"The deployed CHECK inventory changed.")
        session.query("ROLLBACK")
    finally:
        code=session.close()
    ensure(not code and not session.errors,"Reference verification CLI error.")
    template_hash=checked_template(impl)
    evidence={"status":"PASS","verified_utc":datetime.now(timezone.utc).isoformat(),
              "exact_row_counts":actual,"total_rows":sum(actual.values()),
              "baseline_indexes":77,"optional_indexes_remaining":0,"enforced_checks":176,
              "definition_source":source,"baseline_definition_sha256":hash_text(initial),
              "current_table_definition_sha256":hash_text(live),
              "automatic_check_literal_representation_changes":checks,
              "original_report_template_sha256":template_hash,
              "phase7_validated_outputs":40,"baseline_measurements_100k":300,"paired_read_measurements_100k":720,
              "verified_reference_tier":"100k"}
    (RESULTS/"final_reference_verification.json").write_text(json.dumps(evidence,indent=2)+"\n",encoding="utf-8")
    print(f"Preserved exact counts and indexes. Verified {len(checks)} rewritten CHECK expressions across their live rows.")


if __name__=="__main__":
    main()
