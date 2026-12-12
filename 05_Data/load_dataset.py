"""Pilot, verify rollback, or atomically load a reviewed VoltGrid data archive."""

import argparse
from datetime import datetime, timezone
from decimal import Decimal
import gzip
import json
import os
from pathlib import Path
from queue import Empty, Queue
import re
import subprocess
import sys
from threading import Thread
from time import perf_counter

from build_dataset import GENERATED, HERE, ROOT, digest, prefix, schema
from dataset_validation import checks, distributions


sys.path.insert(0,str(ROOT/"04_SQL/10_Testing/Phase_5_3"))
from cases import SCHEMA
from run_tests import COUNTS, client_args, client_env, require_ok, rows_now


# Identity guard. The defaults describe the reviewed reference deployment; every
# value is environment configurable so an authorised host can verify its own
# account, schema, server UUID, port and build without editing this file.
TARGET = "\t".join((
    os.environ.get("VOLTGRID_LOGIN_ACCOUNT", "voltgrid_dev@localhost"),
    os.environ.get("VOLTGRID_DATABASE", "voltgrid"),
    os.environ.get("VOLTGRID_SERVER_UUID", "de866ec0-dcf2-11f1-bc94-244bfe65e2e5"),
    os.environ.get("VOLTGRID_PORT", "3306"),
    os.environ.get("VOLTGRID_SERVER_VERSION", "8.0.46"),
    "1", "1", "1",
))
OWNER_ACCOUNT = os.environ.get("VOLTGRID_OWNER_ACCOUNT", "vg55_owner@localhost")
IDENTITY = ("SELECT CURRENT_USER(),DATABASE(),@@GLOBAL.server_uuid,@@port,VERSION(),"
            "@@SESSION.foreign_key_checks,@@SESSION.unique_checks,@@SESSION.autocommit;")
GUARDS = """SELECT CONCAT(TRIGGER_NAME,':',ACTION_TIMING,':',EVENT_MANIPULATION,':',EVENT_OBJECT_TABLE,':',DEFINER)
FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA='voltgrid' ORDER BY TRIGGER_NAME;"""
GUARD_TABLES = {"audit_logs":"audit_logs","session_charges":"session_charges","meter_readings":"session_energy_records",
                "tariff_versions":"tariff_versions","receipts":"operation_requests"}
EXPECTED_GUARDS = sorted(f"vg55_b{short}_{name}:BEFORE:{operation}:{table}:{OWNER_ACCOUNT}"
    for name,table in GUARD_TABLES.items() for short,operation in (("u","UPDATE"),("d","DELETE")))


def check(condition, message):
    if not condition:
        raise RuntimeError(message)


class Session:
    """Use the native password store and stop the batch at its first SQL error."""
    def __init__(self):
        self.stdout = Queue()
        self.errors = []
        self.process = subprocess.Popen([*client_args(),"--unbuffered"],stdin=subprocess.PIPE,stdout=subprocess.PIPE,
                                        stderr=subprocess.PIPE,cwd=ROOT,env=client_env())
        self.readers = [
            Thread(target=self.read_output,daemon=True),
            Thread(target=self.read_errors,daemon=True),
        ]
        for reader in self.readers:
            reader.start()

    def read_output(self):
        for line in self.process.stdout:
            self.stdout.put(line.decode("utf-8").rstrip("\r\n"))
        self.stdout.put(None)

    def read_errors(self):
        for line in self.process.stderr:
            self.errors.append(line.decode("utf-8",errors="replace").rstrip())

    def send(self, sql):
        self.process.stdin.write(sql if isinstance(sql,bytes) else (sql+"\n").encode("utf-8"))

    def query(self, sql):
        self.send(sql.rstrip().rstrip(";")+";\nSELECT 'VG_DATA_QUERY_COMPLETE';")
        self.process.stdin.flush()
        rows = []
        while True:
            try:
                row = self.stdout.get(timeout=180)
            except Empty:
                raise RuntimeError("Timed out waiting for the native MySQL result.") from None
            if row is None:
                raise RuntimeError("Native MySQL session exited early.")
            if row=="VG_DATA_QUERY_COMPLETE":
                return rows
            rows.append(row)

    def close(self):
        try:
            self.process.stdin.close()
        except (BrokenPipeError,OSError):
            pass
        try:
            code = self.process.wait(timeout=180)
        except subprocess.TimeoutExpired:
            self.process.kill()
            code = self.process.wait()
        for reader in self.readers:
            reader.join(timeout=5)
        return code


def read_counts(rows):
    return {name:int(count) for name,count in (row.split("\t") for row in rows)}


def manifest_for(label):
    check(bool(re.fullmatch(r"[A-Za-z0-9_-]+",label)), "Supply a simple generated archive directory label.")
    folder = GENERATED/label
    manifest = json.loads((folder/"manifest.json").read_text(encoding="utf-8"))
    tables = schema()
    check(manifest["format"]==1 and list(manifest["tables"])==list(tables), "Archive inventory differs.")
    for i,(table,columns) in enumerate(tables.items(),1):
        item = manifest["tables"][table]
        check(item["columns"]==columns and item["file"]==f"{i:02}_{table}.sql.gz" and item["rows"]>=0
              and digest(folder/item["file"])==item["sha256"],f"Archive file differs for {table}.")
    return folder,manifest


def load_inserts(session,folder,manifest):
    for table,item in manifest["tables"].items():
        start = prefix(table,item["columns"]).encode("utf-8")
        count = 0
        with gzip.open(folder/item["file"],"rb") as stream:
            for line in stream:
                check(line.startswith(start) and line.endswith(b";\n") and line.count(b";")==1,
                      f"Archive is not a single INSERT per line for {table}.")
                session.send(line)
                count += 1
        check(bool(count)==bool(item["rows"]), f"INSERT batches disagree with the empty-table declaration for {table}.")


def validate(session,manifest,evidence):
    observed = read_counts(session.query(COUNTS))
    expected = {name:info["rows"] for name,info in manifest["tables"].items()}
    check(observed==expected,"Loaded exact counts differ from the archive.")
    config = manifest["configuration"]
    target = config["tiers"][manifest["tier"]]
    check(observed["charging_sessions"]==target["sessions"] and observed["maintenance_tasks"]==target["maintenance"]
          and observed["users"]==config["users"] and observed["vehicles"]==config["vehicles"],
          "Archive and live counts differ from configured targets.")
    if manifest["tier"]=="100k":
        check(observed["charging_sessions"]>=100000 and observed["session_energy_records"]>=200000
              and observed["maintenance_tasks"]>=5000,"The reference-scale minimum was not met.")
    faults = {}
    for name, statement in checks(SCHEMA):
        result = session.query(statement)
        check(len(result)==1 and result[0].isdigit(),f"Malformed result for {name}.")
        faults[name] = int(result[0])
    evidence.update(counts=observed,violations=faults)
    check(not any(faults.values()),f"Dataset integrity violations: { {k:v for k,v in faults.items() if v} }")
    data = {label:[line.split("\t") for line in session.query(sql)] for label,sql in distributions().items()}
    pairs = {code:(int(stations),int(ports)) for code,stations,ports,_ in data["regions"]}
    planned = {r["code"]:(sum(r["classes"]),sum(n*s for n,s in zip(r["classes"],(2,3,4,6),strict=True)))
               for r in config["regions"]}
    check(pairs==planned,"Regional station or port counts differ from configuration.")
    observed_classes = {(code,int(size)):int(count) for code,size,count in data["station_classes"]}
    class_plan = {(r["code"],size):count for r in config["regions"]
                  for size,count in zip((2,3,4,6),r["classes"],strict=True) if count}
    check(observed_classes==class_plan,"Regional station-size distributions differ.")
    check({code:int(n) for code,n in data["technicians"]}=={r["code"]:r["technicians"] for r in config["regions"]},
          "Regional technician counts differ.")
    captured, refunded = map(Decimal,data["successful_cash"][0])
    data["successful_net_cny"] = str(captured-refunded)
    evidence["distributions"] = data


def verify_schema():
    # The inserts and metadata queries use the literal schema name.
    check(os.environ.get("VOLTGRID_DATABASE", "voltgrid") == "voltgrid",
          "Load only into the voltgrid schema on an isolated MySQL instance.")
    check(require_ok(IDENTITY).strip()==TARGET, "Database identity or connection integrity settings differ.")
    check(require_ok(GUARDS).splitlines()==EXPECTED_GUARDS,"The installed history guard inventory differs.")
    counts = require_ok("""SELECT COUNT(*),SUM(ENGINE='InnoDB') FROM information_schema.TABLES
         WHERE TABLE_SCHEMA='voltgrid' AND TABLE_TYPE='BASE TABLE';""").strip()
    check(counts=="32\t32","Expected all 32 VoltGrid base tables to use InnoDB.")


def gate_commit():
    pilot = GENERATED/"pilot"
    _,manifest = manifest_for("pilot")
    identity = digest(pilot/"manifest.json")
    for mode,codes in (("pilot",0),("failure",1062)):
        item = json.loads((pilot/f"load_{mode}.json").read_text(encoding="utf-8"))
        check(item["status"]=="PASS" and item["manifest_sha256"]==identity and item["expected_sql_error"]==codes
              and not any(item["after_counts"].values()),"Commit requires both successful pilot recovery proofs.")
    return manifest["generator_sha256"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive")
    parser.add_argument("mode",choices=("pilot","failure","commit","validate"))
    args = parser.parse_args()
    folder,manifest = manifest_for(args.archive)
    verify_schema()
    if args.mode=="commit":
        check(manifest["generator_sha256"]==gate_commit(), "The pilot and target must use the verified generator.")
    path = folder/f"load_{args.mode}.json"
    check(not path.exists(),f"An execution record already exists at {path}. Inspect it before another attempt.")
    evidence = dict(started_utc=datetime.now(timezone.utc).isoformat(),mode=args.mode,tier=manifest["tier"],
                    manifest_sha256=digest(folder/"manifest.json"),expected_sql_error=1062 if args.mode=="failure" else 0,
                    commit_requested=False,status="FAIL")
    expected = {name:item["rows"] for name,item in manifest["tables"].items()}
    session = Session()
    error = None
    try:
        check(session.query(IDENTITY)==[TARGET], "The actual loader connection differs.")
        check(session.query("SELECT GET_LOCK('voltgrid.phase6.data_load',0)") == ["1"], "Another dataset runner owns the load lock.")
        check(session.query("SET SESSION time_zone='+00:00'") == [], "Could not select UTC.")
        if args.mode=="validate":
            check(session.query("START TRANSACTION READ ONLY")==[], "Could not open the validation transaction.")
        else:
            check(session.query("START TRANSACTION READ WRITE")==[], "Could not open the load transaction.")
            check(read_counts(session.query(COUNTS))=={name:0 for name in expected}, "Load requires an empty schema.")
            started = perf_counter()
            load_inserts(session,folder,manifest)
            check(session.query("SELECT 'VG_DATA_STAGED'")==["VG_DATA_STAGED"], "The insert stream did not complete.")
            evidence["insertion_seconds"] = round(perf_counter()-started,3)
            # A separate connection must still see the original empty database.
            check(not any(rows_now().values()),"The staged records are visible before commit.")
        now = perf_counter()
        if args.mode=="failure":
            session.send("INSERT INTO regions (region_id,region_code,name) VALUES (1,'FAIL_PROBE','Expected duplicate');")
            session.process.stdin.flush()
        else:
            validate(session,manifest,evidence)
            evidence["validation_seconds"] = round(perf_counter()-now,3)
            if args.mode=="commit":
                evidence["commit_requested"] = True
                now = perf_counter()
                check(session.query("COMMIT;\nSELECT 'VG_COMMITTED'")==["VG_COMMITTED"],"Commit acknowledgement missing.")
                evidence["commit_seconds"] = round(perf_counter()-now,3)
            else:
                check(session.query("ROLLBACK") == [], "The rollback command produced an unexpected result.")
    except Exception as exc:
        error = str(exc)
    finally:
        code = session.close()
        evidence.update(exit_code=code,stderr=session.errors,error=error)
        evidence["after_counts"] = rows_now()
        if args.mode=="failure":
            expected_error = code != 0 and len(session.errors)==1 and "ERROR 1062" in session.errors[0]
        else:
            expected_error = code==0 and not session.errors
        wanted = expected if args.mode in ("commit","validate") else {name:0 for name in expected}
        if not error and expected_error and evidence["after_counts"]==wanted:
            evidence["status"] = "PASS"
        evidence["finished_utc"] = datetime.now(timezone.utc).isoformat()
        path.write_text(json.dumps(evidence,indent=2)+"\n",encoding="utf-8")
    print(f"{args.archive} {args.mode}: {evidence['status']} ({path})",flush=True)
    if evidence["status"]!="PASS":
        print(evidence["error"],*evidence["stderr"],sep="\n",file=sys.stderr)
    return int(evidence["status"]!="PASS")


if __name__=="__main__":
    raise SystemExit(main())
