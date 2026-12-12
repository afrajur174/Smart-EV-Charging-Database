"""Measure VoltGrid workloads through the native CLI with separate plan captures."""

import argparse
import csv
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path
import os
import platform
import random
import shutil
import statistics
import sys
from time import perf_counter_ns

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "04_SQL/09_Queries"))
from run_analytics import EVIDENCE, source, validate
from load_dataset import IDENTITY, TARGET, Session, SCHEMA, client_args, client_env, rows_now

RESULTS = Path(os.environ.get("VOLTGRID_RESULTS", ROOT / "07_Performance_Results"))
CONFIG = json.loads((HERE / "benchmark_config.json").read_text(encoding="utf-8"))
WORKLOADS = {row[0]: row[1:] for row in CONFIG["workloads"]}
METADATA = """SELECT table_name,index_name,non_unique,seq_in_index,column_name,collation,sub_part,index_type,is_visible
              FROM information_schema.STATISTICS WHERE table_schema=DATABASE() ORDER BY table_name,index_name,seq_in_index"""
STORAGE = """SELECT table_name,data_length,index_length FROM information_schema.TABLES
             WHERE table_schema=DATABASE() AND table_type='BASE TABLE' ORDER BY table_name"""
SETTINGS = """SELECT VERSION(),@@GLOBAL.innodb_buffer_pool_size,@@GLOBAL.innodb_flush_log_at_trx_commit,
@@GLOBAL.sync_binlog,@@GLOBAL.log_bin,@@GLOBAL.performance_schema,@@SESSION.time_zone,
@@SESSION.transaction_isolation,@@SESSION.sql_mode,@@SESSION.optimizer_switch,
@@SESSION.foreign_key_checks,@@SESSION.unique_checks,@@GLOBAL.innodb_stats_persistent"""
SETTING_KEYS = ("mysql","innodb_buffer_pool_bytes","innodb_flush_log_at_trx_commit","sync_binlog","binary_log",
                "performance_schema","time_zone","transaction_isolation","sql_mode","optimizer_switch","fk_checks",
                "unique_checks","innodb_stats_persistent")
RAW_FIELDS = ("tier","comparison","workload","variant","round","sequence","client_ms","server_ms","rows","result_sha256")
SUMMARY_FIELDS = ("tier","comparison","workload","variant","n","client_median_ms","client_q1_ms","client_q3_ms",
                  "client_iqr_ms","client_p95_ms","server_median_ms","server_q1_ms","server_q3_ms","server_iqr_ms","server_p95_ms")
DATE_FROM = "c.initiated_at >= '2025-06-30 16:00:00' AND c.initiated_at < '2025-07-31 16:00:00'"
DATE_LOCAL = "DATE(c.initiated_at+INTERVAL 8 HOUR) >= '2025-07-01' AND DATE(c.initiated_at+INTERVAL 8 HOUR) < '2025-08-01'"
SENTINEL = "VG_DATA_QUERY_COMPLETE"


def ensure(condition, message):
    if not condition:
        raise RuntimeError(message)


def quote(identifier):
    ensure(identifier and all(c.isalnum() or c in "_-" for c in identifier), "Invalid SQL identifier.")
    return chr(96) + identifier + chr(96)


def values(rows):
    return [row.split("\t") for row in rows]


def dump(path, value):
    path.write_text(json.dumps(value, indent=2)+"\n", encoding="utf-8")


def csv_out(path, fields, rows):
    with path.open("w", newline="", encoding="utf-8") as stream:
        writer = csv.DictWriter(stream, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)


def sha(payload):
    return hashlib.sha256(payload).hexdigest()


def result_hash(rows):
    # Every workload has deterministic ORDER BY; the payload excludes headings.
    return sha(("\n".join(rows) + ("\n" if rows else "")).encode("utf-8"))


def query_for(label):
    sql = source(WORKLOADS[label][0])
    return sql.replace(DATE_FROM, DATE_LOCAL) if label == "W04" else sql


def rewritten(label):
    if label == "R01":
        return source("VG07-21")
    if label == "R02":
        return """WITH paid AS (SELECT DISTINCT charge_session_id FROM payments WHERE payment_state='succeeded')
SELECT DATE_FORMAT(c.issued_at+INTERVAL 8 HOUR,'%Y-%m') local_month,COUNT(*) uncaptured_charges,SUM(c.amount_cny) uncaptured_cny
FROM session_charges c LEFT JOIN paid p ON p.charge_session_id=c.session_id WHERE p.charge_session_id IS NULL
GROUP BY local_month ORDER BY local_month;"""
    if label == "R03":
        return """WITH cohort AS (
 SELECT * FROM fault_events WHERE detected_at >= '2025-05-31 16:00:00' AND detected_at < '2025-06-30 16:00:00'
), response AS (
 SELECT m.fault_id,COUNT(*) tasks,MIN(m.started_at) first_start
 FROM cohort f JOIN maintenance_tasks m ON m.fault_id=f.fault_id GROUP BY m.fault_id
)
SELECT s.region_id,f.detected_class,COUNT(*) faults,COALESCE(SUM(m.tasks),0) linked_tasks,
ROUND(AVG(TIMESTAMPDIFF(SECOND,f.detected_at,m.first_start))/60,2) mean_response_minutes
FROM cohort f LEFT JOIN charging_ports fp ON fp.port_id=f.port_id
JOIN stations s ON s.station_id=COALESCE(f.station_id,fp.station_id) LEFT JOIN response m USING(fault_id)
GROUP BY s.region_id,f.detected_class ORDER BY s.region_id,f.detected_class;"""
    raise ValueError(label)


def identity(session, tier):
    ensure(session.query(IDENTITY)==[TARGET], "Unexpected native CLI target.")
    schema = CONFIG["tiers"][tier]
    session.query(f"USE {quote(schema)}")
    ensure(session.query("SELECT DATABASE()")==[schema], "Unexpected selected tier schema.")
    session.query("SET SESSION time_zone='+00:00'; SET SESSION profiling=1; SET SESSION profiling_history_size=12;")
    session.query("SET SESSION optimizer_switch='use_invisible_indexes=off'")


def relative_counts(session):
    sql = " UNION ALL ".join(f"SELECT '{t}',COUNT(*) FROM {quote(t)}" for t in SCHEMA)
    return {name: int(n) for name,n in values(session.query(sql))}


def grab_inventory(session):
    session.query("SET SESSION information_schema_stats_expiry=0")
    return {"indexes":values(session.query(METADATA)), "storage":values(session.query(STORAGE))}


def capture_environment(session, directory, tier, inventory):
    import ctypes
    import subprocess
    mem = ctypes.create_string_buffer(64)
    ctypes.c_ulong.from_buffer(mem).value = 64
    physical_ram = None
    if os.name == "nt" and ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(mem)):
        physical_ram = int.from_bytes(mem.raw[8:16], "little")
    cpu = platform.processor()
    if os.name == "nt":
        import winreg
        with winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE, r"HARDWARE\DESCRIPTION\System\CentralProcessor\0") as reg:
            cpu, _ = winreg.QueryValueEx(reg, "ProcessorNameString")
    ver = subprocess.run([client_args()[0],"--no-defaults","--version"],env=client_env(),check=True,
                         capture_output=True,text=True).stdout.strip()
    script_sha = sha(Path(__file__).read_bytes())
    dump(directory/"environment.json",dict(
        captured_utc=datetime.now(timezone.utc).isoformat(),target=CONFIG["tiers"][tier],
        os=platform.platform(),python=platform.python_version(),client=ver,cpu=cpu,logical_cpus=os.cpu_count(),
        physical_ram_bytes=physical_ram,workspace_disk_bytes=shutil.disk_usage(ROOT).total,
        server_settings=dict(zip(SETTING_KEYS,session.query(SETTINGS)[0].split("\t"),strict=True)),
        integrity_index_count=len({tuple(row[:2]) for row in inventory["indexes"]}), runner_sha256=script_sha,
        cache_condition="single persistent connection, three warm-ups, shared buffer pool, no cold-cache claim",
        instrumentation="client clock through full output and framing SELECT; server Duration from SHOW PROFILES",
        granted_performance_schema_statement_history=False,
        quantile_method="linear interpolation at (n-1)*p"))


def perform(session, sql):
    statement = " ".join(line.strip() for line in sql.splitlines())
    start = perf_counter_ns()
    rows = session.query(statement)
    client_ms = (perf_counter_ns()-start)/1e6
    events = [row.split("\t",2) for row in session.query("SHOW PROFILES")]
    events = [fields for fields in events if len(fields)==3 and fields[0].isdigit()]
    ensure(len(events)>=2 and SENTINEL in events[-1][2] and SENTINEL not in events[-2][2],
           "SHOW PROFILES did not isolate the measured statement.")
    return client_ms, float(events[-2][1])*1000, len(rows), result_hash(rows)


def plans(session, directory, sql, name):
    for method,prefix in (("explain","EXPLAIN FORMAT=JSON "),("analyze","EXPLAIN ANALYZE FORMAT=TREE ")):
        text = "\n".join(session.query(prefix+sql)) + "\n"
        ensure(bool(text.strip()), f"Empty {method} output for {name}")
        (directory/(name+"."+method+".txt")).write_text(text,encoding="utf-8")
    (directory/(name+".sql")).write_text(sql.rstrip()+"\n",encoding="utf-8")


def percentile(series, p):
    ordered = sorted(series)
    offset = (len(ordered)-1)*p
    lo = int(offset)
    hi = min(lo+1,len(ordered)-1)
    return ordered[lo]+(offset-lo)*(ordered[hi]-ordered[lo])


def summarize(rows):
    groups = {}
    for row in rows:
        key = tuple(row[field] for field in ("tier","comparison","workload","variant"))
        groups.setdefault(key,[]).append(row)
    for key,group in groups.items():
        stats = dict(zip(SUMMARY_FIELDS[:4],key))
        stats["n"] = len(group)
        for kind in ("client","server"):
            values_ = [float(row[kind+"_ms"]) for row in group]
            q1,q3 = percentile(values_,.25),percentile(values_,.75)
            for label,value in (("median",statistics.median(values_)),("q1",q1),("q3",q3),
                                ("iqr",q3-q1),("p95",percentile(values_,.95))):
                stats[f"{kind}_{label}_ms"] = round(value,6)
        yield stats


def check_expected_tier(session,tier):
    path = ROOT/"05_Data/generated"/tier/"manifest.json"
    archive = json.loads(path.read_text(encoding="utf-8"))
    expected = {table:item["rows"] for table,item in archive["tables"].items()}
    observed = relative_counts(session)
    ensure(observed==expected,"Unexpected dataset row counts.")
    return {"archive_manifest_sha256":sha(path.read_bytes()),"exact_counts":observed}


def run_baseline(session,tier,directory):
    inventory=grab_inventory(session)
    ensure(len({tuple(row[:2]) for row in inventory["indexes"]})==77,"Expected the 77-index baseline.")
    capture_environment(session,directory,tier,inventory)
    checked=check_expected_tier(session,tier)
    evidence={}
    plan_dir=directory/"plans"
    plan_dir.mkdir()
    measurements=[]
    order=list(WORKLOADS)
    random.Random(570610).shuffle(order)
    session.query("START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY")
    analytics=json.loads((EVIDENCE/"analytics_results.json").read_text(encoding="utf-8"))
    expected={record["id"]:record for record in analytics["records"]}
    ensure(analytics["status"]=="PASS" and len(expected)==40,"Phase 7 acceptance is required.")
    for label in order:
        sql=query_for(label)
        phase7=expected[WORKLOADS[label][0]]
        validation=phase7["validation"]
        if tier=="100k":
            answer=(EVIDENCE/"outputs"/(phase7["id"]+".tsv")).read_text(encoding="utf-8").splitlines()[1:]
        else:
            answer=session.query(sql)
            validation=validate(phase7, phase7["columns"], answer, session)
        predicted=result_hash(answer)
        for round_no in range(1, CONFIG["warmups"]+CONFIG["repetitions"]+1):
            client,server,n,digest=perform(session,sql)
            ensure(digest==predicted,f"Unexpected or unstable workload results for {label}.")
            if round_no>CONFIG["warmups"]:
                measurements.append(dict(tier=tier,comparison="B0",workload=label,variant="B0",
                    round=round_no-CONFIG["warmups"],sequence=len(measurements)+1,client_ms=round(client,6),
                    server_ms=round(server,6),rows=n,result_sha256=digest))
        evidence[label]={"query_id":WORKLOADS[label][0],"result_sha256":predicted,"result_rows":n,"validation":validation}
        print(f"{tier} {label} 3 warmups, 30 measured, {n} rows",flush=True)
    for label in order:
        plans(session,plan_dir,query_for(label),label)
    session.query("ROLLBACK")
    ensure(relative_counts(session)==checked["exact_counts"],"Read-only experiment changed counts.")
    ensure(grab_inventory(session)["indexes"]==inventory["indexes"],"Read-only experiment changed indexes.")
    dump(directory/"inventory.json",{**checked,**inventory,"workloads":evidence,"measured_order":order})
    csv_out(directory/"raw_timings.csv",RAW_FIELDS,measurements)
    csv_out(directory/"summary.csv",SUMMARY_FIELDS,summarize(measurements))


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tier",choices=CONFIG["tiers"])
    args=parser.parse_args()
    directory=RESULTS/"baseline"/args.tier
    directory.mkdir(parents=True,exist_ok=False)
    session=Session()
    try:
        identity(session,args.tier)
        run_baseline(session,args.tier,directory)
    finally:
        code=session.close()
        if code or session.errors:
            dump(directory/"client_error.json",{"exit_code":code,"errors":session.errors})
    ensure(not code and not session.errors,"Native CLI did not complete cleanly.")
    dump(directory/"status.json",{"status":"PASS","finished_utc":datetime.now(timezone.utc).isoformat()})


if __name__=="__main__":
    main()
