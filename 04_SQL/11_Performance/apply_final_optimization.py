"""Install the one retained VoltGrid index after all physical comparisons pass."""

from datetime import datetime, timezone
from hashlib import sha256

from benchmark import ROOT, RESULTS, WORKLOADS, SCHEMA, Session, ensure, dump, grab_inventory
from benchmark import identity, plans, query_for, relative_counts, result_hash, rewritten, quote
from consolidate import TIERS, rows, read
from load_dataset import EXPECTED_GUARDS, GUARDS
from optimize import metadata_keys

TABLE = "charging_sessions"
INDEX = "ix_vg09_sessions_initiated"
KEY = (TABLE, INDEX)
INDEX_ROW = [TABLE, INDEX, "1", "1", "initiated_at", "A", "NULL", "BTREE", "YES"]
SQL_PATH = ROOT/"04_SQL/11_Performance/02_retain_daily_meter_index.sql"
EXPECTED_SQL = f"CREATE INDEX {quote(INDEX)} ON {quote('voltgrid')}.{quote(TABLE)} ({quote('initiated_at')}) VISIBLE;"
BASELINE = RESULTS/"baseline/100k"
EVIDENCE = RESULTS/"final_optimization"


def index_inventory(session):
    return metadata_keys(grab_inventory(session))


def deployment_ddl(session):
    return [line for table in SCHEMA for line in session.query(f"SHOW CREATE TABLE {quote(table)}")]


def verify_reads(session, baseline):
    expected = baseline["workloads"]
    verified = {}
    session.query("START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY")
    for label in WORKLOADS:
        data = session.query(query_for(label))
        digest = result_hash(data)
        ensure(digest == expected[label]["result_sha256"] and len(data) == expected[label]["result_rows"],
               f"Deployed index changed the business results for {label}.")
        verified[label] = {"rows":len(data),"result_sha256":digest}
    rewrite = rewritten("R03")
    result = session.query(rewrite)
    ensure(result_hash(result) == expected["W10"]["result_sha256"] and len(result) == expected["W10"]["result_rows"],
           "The recommended June service rewrite changed the result.")
    verified["R03"] = {"rows":len(result),"result_sha256":result_hash(result)}
    plans(session, EVIDENCE, query_for("W05"), "W05-final")
    plans(session, EVIDENCE, rewrite, "W10-rewrite-final")
    text = (EVIDENCE/"W05-final.analyze.txt").read_text(encoding="utf-8")
    ensure(INDEX in text and "Covering index range scan" in text,
           "The live metering plan did not use the retained range index.")
    session.query("ROLLBACK")
    return verified


def rollback_candidate(baseline_indexes):
    cleaner = Session()
    try:
        identity(cleaner,"100k")
        current = index_inventory(cleaner)
        if KEY in current:
            ensure(current == {**baseline_indexes,KEY:[INDEX_ROW]}, "Unexpected live inventory. Candidate cleanup stopped.")
            cleaner.query(f"DROP INDEX {quote(INDEX)} ON {quote('voltgrid')}.{quote(TABLE)}")
        ensure(index_inventory(cleaner) == baseline_indexes, "Cleanup did not restore the baseline indexes.")
    finally:
        code = cleaner.close()
    ensure(not code and not cleaner.errors, "Candidate cleanup CLI failed.")


def main():
    baseline = read(BASELINE/"inventory.json")
    baseline_indexes = metadata_keys(baseline)
    ensure(len(baseline_indexes) == 77, "Expected 77 recorded baseline indexes.")
    scores = rows(RESULTS/"optimization_across_tiers.csv")
    chosen = [r for r in scores if (r["comparison"],r["workload"])==("I01","W05")]
    service = [r for r in scores if (r["comparison"],r["workload"])==("R03","W10")]
    for cases in (chosen, service):
        ensure(len(cases)==3 and {c["tier"] for c in cases}==set(TIERS)
               and all(float(c["median_improvement_pct"])>=10 for c in cases),
               "Retained candidate lacks three-tier evidence.")
    ensure(len(scores)==36, "Unexpected comparison inventory.")
    sql = SQL_PATH.read_text(encoding="utf-8").strip()
    ensure(sql==EXPECTED_SQL,"The approved normalized deployment statement differs.")
    EVIDENCE.mkdir(exist_ok=False)
    before_state = read(RESULTS/"final_reference_verification.json")
    ensure(before_state["status"]=="PASS" and before_state["baseline_indexes"]==77
           and before_state["optional_indexes_remaining"]==0,"Pre-deployment reference evidence is missing.")
    approved_impl = read(ROOT/"04_SQL/12_Export/FINAL_IMPLEMENTATION_MANIFEST.json")
    template, = ROOT.glob("*.doc")
    template_hash = sha256(template.read_bytes()).hexdigest()
    ensure(template_hash==approved_impl["course_template_sha256"],"Original university template hash differs.")
    session = Session()
    created = False
    verified = False
    evidence = {"status":"FAIL"}
    try:
        identity(session,"100k")
        before = grab_inventory(session)
        ensure(metadata_keys(before)==baseline_indexes and relative_counts(session)==baseline["exact_counts"]
               and session.query(GUARDS)==EXPECTED_GUARDS, "Reference data, indexes or guards differ.")
        ddl_before = deployment_ddl(session)
        session.query(sql)
        created = True
        after = grab_inventory(session)
        ensure(metadata_keys(after)=={**baseline_indexes,KEY:[INDEX_ROW]}, "Unexpected final index definitions.")
        final_ddl = deployment_ddl(session)
        extra_line = f"  KEY {quote(INDEX)} ({quote('initiated_at')}),"
        ensure(final_ddl.count(extra_line)==1 and [line for line in final_ddl if line!=extra_line]==ddl_before,
               "The final DDL differs beyond the selected index.")
        outcomes = verify_reads(session,baseline)
        retained = relative_counts(session)
        ensure(retained==baseline["exact_counts"] and session.query(GUARDS)==EXPECTED_GUARDS,
               "The protected reference inventory changed during deployment.")
        evidence.update(
            status="PASS",post_install_verified_utc=datetime.now(timezone.utc).isoformat(),
            optional_index=INDEX,baseline_integrity_indexes=77,total_indexes=78,
            exact_counts=retained,total_rows=sum(retained.values()),workloads=outcomes,
            representative_plan="W05-final.analyze.txt",university_template_sha256=template_hash,
            table_ddl_changes=["One visible secondary index on charging_sessions.initiated_at"],
            chosen_meter_evidence=chosen, retained_rewrite_evidence=service,
            allocation_snapshot_before=before["storage"],allocation_snapshot_after=after["storage"])
        verified = True
    except BaseException as exc:
        evidence.update(error=str(exc))
        raise
    finally:
        code = session.close()
        evidence.update(native_exit=code,errors=session.errors)
        if created and (not verified or code or session.errors):
            rollback_candidate(baseline_indexes)
            evidence.update(status="FAIL",candidate_cleanup="Original index inventory restored.")
        dump(EVIDENCE/"deployment.json",evidence)
    ensure(not code and not session.errors, "Final deployment CLI failed.")
    print("PASS. One visible metering index, all 77 baseline indexes, and 3,145,336 preserved reference rows.")


if __name__ == "__main__":
    main()
