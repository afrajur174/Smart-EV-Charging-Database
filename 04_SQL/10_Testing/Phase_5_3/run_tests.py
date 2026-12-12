"""Run approved VoltGrid Phase 5.3 probes through the configured MySQL CLI."""

import argparse
import csv
from collections import Counter
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
from xml.etree import ElementTree

from cases import FIXTURES, ROOT, RULES, SCHEMA, all_cases, insert, qualified


HERE = Path(__file__).resolve().parent
LOGS = ROOT / "04_SQL" / "Execution_Logs"
VERIFIERS = ROOT / "04_SQL" / "10_Testing"

# Connection settings are environment configurable so the suite can run on any
# authorised host. The defaults match the reviewed reference deployment.
LOGIN_PATH = os.environ.get("VOLTGRID_LOGIN_PATH", "voltgrid")
HOST = os.environ.get("VOLTGRID_HOST", "127.0.0.1")
PORT = os.environ.get("VOLTGRID_PORT", "3306")
DB_USER = os.environ.get("VOLTGRID_USER", "voltgrid_dev")
DATABASE = os.environ.get("VOLTGRID_DATABASE", "voltgrid")
CHARSET = os.environ.get("VOLTGRID_CHARSET", "utf8mb4")
TIMEZONE = "SET SESSION time_zone = '+00:00';\n"
START = TIMEZONE + "START TRANSACTION;\n"
IDENTITY = "SELECT VERSION(), CURRENT_USER(), DATABASE(), @@port, @@SESSION.foreign_key_checks, " \
           "@@SESSION.sql_mode, @@SESSION.transaction_isolation, @@SESSION.time_zone;"
COUNTS = " UNION ALL ".join(f"SELECT '{name}', COUNT(*) FROM {qualified(name)}" for name in SCHEMA) + ";"
ERROR = re.compile(r"ERROR (\d+) \(([A-Z0-9]+)\) at line (\d+): (.+)", re.DOTALL)
RESULT_FIELDS = (
    "test_id", "category", "relation", "target", "expected_error", "actual_error", "sqlstate",
    "reported_name", "status", "timestamp_utc", "cleanup", "exit_code", "actual_result", "warnings", "notes",
)
FK_GENERIC = {1451:1217, 1452:1216}


def utc():
    return datetime.now(timezone.utc).isoformat()


def executable():
    explicit = os.environ.get("VOLTGRID_MYSQL")
    if explicit:
        if not Path(explicit).is_file():
            raise RuntimeError(f"VOLTGRID_MYSQL does not point to an existing file: {explicit}")
        return explicit
    for name in ("mysql.exe", "mysql"):
        path = shutil.which(name)
        if path:
            return path
    for variable in ("ProgramFiles", "ProgramFiles(x86)"):
        root = Path(os.environ.get(variable, r"C:\Program Files")) / "MySQL"
        for candidate in sorted(root.glob("MySQL Server */bin/mysql.exe")) + sorted(root.glob("*/bin/mysql.exe")):
            if candidate.is_file():
                return str(candidate)
    raise RuntimeError("The approved MySQL CLI is unavailable. Set VOLTGRID_MYSQL to its full path.")


def client_args(*, xml=False):
    return [executable(), "--no-defaults", f"--login-path={LOGIN_PATH}", "--protocol=TCP",
            f"--host={HOST}", f"--port={PORT}", f"--user={DB_USER}", f"--database={DATABASE}",
            f"--default-character-set={CHARSET}", "--connect-timeout=5", "--skip-reconnect",
            "--binary-mode", "--local-infile=0",
            *(["--xml"] if xml else ["--batch", "--raw", "--skip-column-names"])]


def client_env():
    env = dict(os.environ)
    env.pop("MYSQL_PWD", None)
    return env


def invoke(sql, *, xml=False):
    # No credentials are read by Python and no password is passed to a process.
    result = subprocess.run(client_args(xml=xml), input=(sql+"\n").encode("utf-8"), capture_output=True,
                            timeout=30, cwd=ROOT, env=client_env(), check=False)
    return result.returncode, result.stdout.decode("utf-8"), result.stderr.decode("utf-8")


def require_ok(sql):
    code, out, err = invoke(sql)
    if code or err:
        raise RuntimeError(f"Read-only probe failed with exit {code}: {err}")
    return out


def rows_now():
    return {name:int(count) for name,count in (line.split("\t") for line in require_ok(COUNTS).splitlines())}


def read_xml(out):
    raw = re.sub(r'<\?xml version="1.0"\?>', "", out)
    return [
        [{field.attrib["name"]:field.text for field in row.findall("field")} for row in result.findall("row")]
        for result in ElementTree.fromstring("<results>"+raw+"</results>").findall("resultset")
    ]


def metadata(folder, label, *, expected_objects=()):
    paths = sorted(VERIFIERS.glob("00[0-5]_*.sql"))
    prefixes = [path.name[:3] for path in paths]
    missing = [f"{i:03}" for i in range(6) if f"{i:03}" not in prefixes]
    if missing:
        raise RuntimeError("Missing metadata verifier scripts for " + ", ".join(missing))
    if len(prefixes) != len(set(prefixes)):
        raise RuntimeError("Duplicate metadata verifier prefix in " + str(VERIFIERS))

    result = {}
    for path in paths:
        sql = path.read_text(encoding="utf-8")
        code, out, err = invoke(TIMEZONE + "START TRANSACTION READ ONLY;\n" + sql, xml=True)
        (folder / f"{label}-{path.stem}.xml").write_text(out, encoding="utf-8")
        (folder / f"{label}-{path.stem}.stderr.txt").write_text(err, encoding="utf-8")
        if code or err:
            raise RuntimeError(f"Metadata verifier failed: {path.name} ({code}): {err}")
        result[path.name[:3]] = read_xml(out)

    expected = {
        "base_tables": "32", "indexes_total": "77", "primary_keys": "32",
        "unique_keys": "17", "foreign_keys": "43", "enforced_checks": "176",
    }
    if result["000"] != [[expected]]:
        raise RuntimeError(f"Unexpected baseline inventory: {result['000']}")

    tables, = result["001"]
    columns, = result["002"]
    keys, references = result["003"]
    checks, = result["004"]
    objects, = result["005"]
    collation = "utf8mb4_0900_ai_ci"
    actual_tables = {(r["tbl"], r["storage_engine"], r["collation_name"], r["schema_collation"]) for r in tables}
    if actual_tables != {(name, "InnoDB", collation, collation) for name in SCHEMA}:
        raise RuntimeError("Unexpected table name, storage engine or collation.")

    expected_columns = set()
    expected_keys = set()
    expected_refs = set()
    expected_checks = set()
    for name, table in SCHEMA.items():
        for pos, (column, declaration) in enumerate(table.columns.items(), 1):
            sql_type = re.split(r" CHARACTER SET | NOT NULL| NULL", declaration, maxsplit=1)[0]
            nullable = "NO" if " NOT NULL" in declaration else "YES"
            expected_columns.add((name, column, pos, sql_type, nullable))
        expected_keys.add((name, "PRIMARY", ",".join(table.primary)))
        for key, fields in table.unique.items():
            expected_keys.add((name, key, ",".join(fields)))
        for fk in table.foreign:
            pairs = zip(fk.columns, fk.parent_columns, strict=True)
            for pos, (column, parent_column) in enumerate(pairs, 1):
                expected_refs.add((name, fk.name, column, pos, fk.parent, parent_column))
        expected_checks.update((name, check) for check in table.checks)

    actual_columns = {(r["tbl"], r["col"], int(r["position_no"]), r["sql_type"], r["nullable"]) for r in columns}
    if actual_columns != expected_columns:
        raise RuntimeError("Column order, type or nullability differs from the table files.")
    if {(r["tbl"], r["idx"], r["key_columns"]) for r in keys} != expected_keys:
        raise RuntimeError("Primary or unique key definitions differ from the table files.")
    actual_refs = {
        (r["tbl"], r["fk"], r["col"], int(r["position_no"]), r["parent_tbl"], r["parent_col"])
        for r in references
    }
    if actual_refs != expected_refs or any(
        r["local_parent"] != "1" or r["on_update_rule"] != "RESTRICT" or r["on_delete_rule"] != "RESTRICT"
        for r in references
    ):
        raise RuntimeError("Foreign key targets or restriction rules differ from the table files.")
    if {(r["tbl"], r["check_name"]) for r in checks} != expected_checks or any(
        r["active"] != "YES" or not r["expression_text"] for r in checks
    ):
        raise RuntimeError("Expected all named CHECK constraints to be present and enforced.")
    if sorted((r["object_kind"], r["object_name"]) for r in objects) != sorted(expected_objects):
        raise RuntimeError("Unexpected routines, events, views or triggers for this test stage.")
    return result


def snapshot(folder, label):
    counts = rows_now()
    ddl = require_ok("\n".join(f"SHOW CREATE TABLE {qualified(table)};" for table in SCHEMA))
    (folder / f"{label}-show-create-tables.txt").write_text(ddl,encoding="utf-8")
    state = {
        "captured_utc":utc(), "counts":counts,
        "show_create_sha256":hashlib.sha256(ddl.encode("utf-8")).hexdigest(),
        "session":require_ok(TIMEZONE + IDENTITY).splitlines()[0].split("\t"),
        "fixture_absence_method":"Exact counts of every table equal zero. No row is present to retain a fixture.",
    }
    (folder / f"{label}-state.json").write_text(json.dumps(state,indent=2)+"\n",encoding="utf-8")
    return state


def confirm_identity():
    session = require_ok(IDENTITY).splitlines()[0].split("\t")
    expected = [os.environ.get("VOLTGRID_SERVER_VERSION", "8.0.46"),
                os.environ.get("VOLTGRID_LOGIN_ACCOUNT", "voltgrid_dev@localhost"), DATABASE, PORT, "1"]
    if DATABASE != "voltgrid" or session[:5] != expected:
        raise RuntimeError(f"Wrong server, account, database, port or FK settings: {session[:5]}")
    if require_ok("SELECT @@GLOBAL.server_uuid;").strip() != os.environ.get(
        "VOLTGRID_SERVER_UUID", "de866ec0-dcf2-11f1-bc94-244bfe65e2e5"
    ):
        raise RuntimeError("Unexpected MySQL server UUID.")
    if not set(session[5].split(",")) & {"STRICT_TRANS_TABLES","STRICT_ALL_TABLES"}:
        raise RuntimeError("Strict SQL mode is required for the prepared precision probes.")
    return session


def prepare(cases):
    with (HERE / "test_cases.csv").open("w",encoding="utf-8",newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(("test_id","category","relation","constraint_or_column","rule","prerequisite","fixture_sql",
                         "operation_sql","expected_value","expected_mysql_error","expected_named_diagnostic",
                         "expected_warning","actual_result","pass_criteria","cleanup","requirement","limitations"))
        for case in cases:
            req = RULES.get(case.table,"NFR-004") + " and NFR-001"
            criterion = ("Require the detailed named FK diagnostic or its documented generic equivalent at the isolated statement."
                         if case.error in FK_GENERIC else
                         "Require the specific server error and named diagnostic at the target statement."
                         if case.error else "Require success, the declared output and explicit rollback marker.")
            writer.writerow((case.id,case.category,case.table,case.target,case.rule,
                             "Authenticated dedicated session, strict SQL mode, FK checks on and all baseline tables empty.",
                             "\n".join(case.fixture),"\n".join(case.operation)," | ".join(case.result),expected_codes(case),
                             case.diagnostic,case.warning,"Join test_id to the execution CSV",criterion,
                             "Explicit ROLLBACK on success or server rollback on client disconnect. Fresh connection checks all counts.",
                             req,case.notes))
    with (HERE / "constraint_coverage.csv").open("w",encoding="utf-8",newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(("kind","table","constraint","positive_controls","targeted_probes"))
        for name,t in SCHEMA.items():
            writer.writerow(("PRIMARY",name,"PRIMARY","BASE-"+name,"PK-DUP-"+name))
            for key in t.unique:
                extra = " | UQ-NULL-FULFILLMENT" if key == "uq_charging_sessions_reservation_id" else ""
                writer.writerow(("UNIQUE",name,key,"BASE-"+name+extra,"UQ-DUP-"+key))
            for k in t.foreign:
                optional = " | FK-NULL-"+k.name if "NOT NULL" not in t.columns[k.columns[-1]] else ""
                writer.writerow(("FOREIGN KEY",name,k.name,"FK-OK-"+k.name+optional,
                                 " | ".join(p+k.name for p in ("FK-MISS-","FK-DEL-","FK-UPD-"))))
            for k in t.checks:
                writer.writerow(("CHECK",name,k,"BASE-"+name+"; valid setup row in the named CK test","CK-"+k))
            for column,definition in t.columns.items():
                if "NOT NULL" in definition:
                    writer.writerow(("NOT NULL",name,column,"BASE-"+name,f"NN-{name}-{column}"))
    fixture = "\n".join(insert(t, FIXTURES[t]) for t in SCHEMA)
    (HERE/"fixtures.sql").write_text("-- Transaction-scoped fixture reference. No committed data.\n"+
                                    START+fixture+"\nROLLBACK;\n",encoding="utf-8")


def sql_for(case):
    setup = START + "".join(s+"\n" for s in case.fixture) + "SELECT 'P53_TARGET';\n"
    body = "\n".join(case.operation) + "\n"
    return (setup + body + "SELECT 'P53_COMPLETE';\nROLLBACK;\nSELECT 'P53_ROLLED_BACK';\n",
            setup.count("\n")+1, setup.count("\n")+body.count("\n"))


def expected_codes(case):
    if case.error in FK_GENERIC:
        return f"{case.error} or {FK_GENERIC[case.error]}"
    return case.error or ""


def classify(case, execution, line_range):
    code,out,err = execution
    lines = out.splitlines()
    actual = actual_state = name = ""
    measure = tuple(x for line in lines if line.startswith("MEASURE\t") for x in line.split("\t")[1:])
    ref = ERROR.search(err)
    passed = "P53_TARGET" in lines
    if case.error:
        if ref:
            raw_code, actual_state, line, message = ref.groups()
            actual = int(raw_code)
            if actual in {1451,1452}:
                found = re.search(r"CONSTRAINT `([^`]+)`",message)
            elif actual == 1062:
                found = re.search(r"for key '([^']+)'",message)
            elif actual == 3819:
                found = re.search(r"constraint '([^']+)'",message,re.I)
            else:
                found = re.search(r"(?:column|field) '([^']+)'",message,re.I)
            name = found[1].rsplit(".",1)[-1] if found else ""
            detailed = actual == case.error and name == case.diagnostic
            generic_fk = case.error in FK_GENERIC and actual == FK_GENERIC[case.error] and actual_state == "23000"
            passed &= (code != 0 and (detailed or generic_fk) and
                       line_range[0] <= int(line) <= line_range[1] and "P53_COMPLETE" not in lines)
        else:
            passed = False
    else:
        passed &= code == 0 and not err and "P53_ROLLED_BACK" in lines and measure == case.result
        if case.warning:
            passed &= any(re.match(rf"(?:Warning|Note)\t{case.warning}\t",line) for line in lines)
    return passed,actual,actual_state,name,measure


def run(cases, tag):
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
    folder = LOGS / f"{stamp}-phase5_3-{tag}"
    folder.mkdir(parents=True)
    print(f"Evidence: {folder}",flush=True)
    counts = Counter()
    categories = Counter()
    rounding = []
    before = before_meta = after = None
    run_error = None
    try:
        session = confirm_identity()
        (folder / "initial-session.tsv").write_text("\t".join(session)+"\n",encoding="utf-8")
        before = snapshot(folder,"before")
        if set(before["counts"]) != set(SCHEMA) or any(before["counts"].values()):
            raise RuntimeError("Existing data or unexpected relations found. Fixture execution requires an isolation review.")
        before_meta = metadata(folder,"before")
        with (folder/"test_results.csv").open("w",encoding="utf-8",newline="") as result_file, \
             (folder/"case_transcripts.jsonl").open("w",encoding="utf-8") as transcript:
            writer = csv.DictWriter(result_file,fieldnames=RESULT_FIELDS)
            writer.writeheader()
            for case in cases:
                sql, first, last = sql_for(case)
                stamp = utc()
                execution = invoke(sql)
                passed,actual,state,name,values = classify(case,execution,(first,last))
                cleanup = rows_now() == before["counts"]
                code,out,err = execution
                privilege_block = actual in {1044,1142,1143,1227} and cleanup
                status = "BLOCKED" if privilege_block else ("PASS" if passed and cleanup else "FAIL")
                writer.writerow(dict(test_id=case.id,category=case.category,relation=case.table,target=case.target,
                                     expected_error=expected_codes(case),actual_error=actual,sqlstate=state,
                                     reported_name=name,status=status,timestamp_utc=stamp,
                                     cleanup="All 32 exact counts zero" if cleanup else "Snapshot mismatch",
                                     exit_code=code,actual_result=err.strip() or " | ".join(values) or "Accepted",
                                     warnings=" | ".join(line for line in out.splitlines()
                                                         if re.match(r"(?:Note|Warning)\t",line)),
                                     notes=case.notes))
                transcript.write(json.dumps(dict(test_id=case.id,timestamp_utc=stamp,sql=sql,
                                                 stdout=out,stderr=err,exit_code=code,
                                                 target_lines=[first,last],cleanup=cleanup))+"\n")
                result_file.flush()
                transcript.flush()
                counts[status] += 1
                categories[(case.category,status)] += 1
                if case.category == "Monetary parity":
                    rounding.append((case.id,*case.result,values[-1] if values else "",status))
                if status != "PASS":
                    raise RuntimeError(f"{status} {case.id}: {err or out} (cleanup={cleanup})")
                if counts["PASS"] % 50 == 0:
                    print(f"{counts['PASS']} cases passed with cleanup",flush=True)
        with (folder/"rounding_parity.csv").open("w",encoding="utf-8",newline="") as stream:
            writer=csv.writer(stream)
            writer.writerow(("test_id","energy_kwh","rate_cny_per_kwh","python_exact_product",
                             "python_half_up","mysql_round","status"))
            writer.writerows(rounding)
    except Exception as error:
        run_error = str(error)
        print(run_error,flush=True)
    finally:
        if before:
            after = snapshot(folder,"after")
            after_meta = metadata(folder,"after")
            unchanged = (after["counts"] == before["counts"] and after["show_create_sha256"] == before["show_create_sha256"]
                         and after_meta == before_meta)
        else:
            unchanged = False
        summary = dict(prepared=len(all_cases()),selected=len(cases),executed=sum(counts.values()),
                       results=dict(counts),by_category=[dict(category=k[0],status=k[1],count=v)
                                                          for k,v in sorted(categories.items())],
                       unchanged=unchanged,error=run_error)
        (folder/"summary.json").write_text(json.dumps(summary,indent=2)+"\n",encoding="utf-8")
        print(json.dumps(summary),flush=True)
    return 0 if not run_error and unchanged else 1


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--prepare",action="store_true",help="Write deterministic plan artifacts without database access.")
    parser.add_argument("--only",help="Run cases whose IDs match this regular expression.")
    args=parser.parse_args()
    cases=all_cases()
    if args.prepare:
        prepare(cases)
        print(f"Prepared {len(cases)} cases.")
        return 0
    if args.only:
        selected=[case for case in cases if re.search(args.only,case.id)]
        if not selected:
            parser.error("No matching cases.")
        return run(selected,"targeted")
    return run(cases,"full")


if __name__ == "__main__":
    raise SystemExit(main())
