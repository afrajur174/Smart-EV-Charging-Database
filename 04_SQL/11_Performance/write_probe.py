"""Measure the leading VoltGrid index's INSERT cost on session-local InnoDB copies."""

import argparse
import json

from benchmark import CONFIG, RESULTS, RAW_FIELDS, SUMMARY_FIELDS, Session, csv_out, dump, ensure, grab_inventory
from benchmark import identity, perform, quote, relative_counts, summarize
from optimize import metadata_keys


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("candidate",choices=[row[0] for row in CONFIG["indexes"]])
    opt=parser.parse_args()
    label,table,name,columns,_,_=next(row for row in CONFIG["indexes"] if row[0]==opt.candidate)
    ensure(table=="charging_sessions","This write fixture is defined for charging sessions only.")
    base=RESULTS/"baseline/100k/inventory.json"
    baseline=json.loads(base.read_text(encoding="utf-8"))
    path=RESULTS/"optimization/100k"/(label+"-write-probe")
    path.mkdir(exist_ok=False)
    originals=metadata_keys(baseline)
    nrows=5000
    schemas={"control":"vg09_write_control","candidate":"vg09_write_candidate"}
    session=Session()
    output=[]
    try:
        identity(session,"100k")
        ensure(metadata_keys(grab_inventory(session))==originals,"Protected reference indexes differ.")
        for target in schemas.values():
            session.query(f"CREATE TEMPORARY TABLE {quote(target)} LIKE {quote(table)}")
        session.query(f"CREATE INDEX {quote(name)} ON {quote(schemas['candidate'])} ({','.join(map(quote,columns))})")
        statements={
            kind: f"INSERT INTO {quote(target)} SELECT * FROM {quote(table)} WHERE session_id BETWEEN 1 AND {nrows} ORDER BY session_id"
            for kind,target in schemas.items()
        }
        for i in range(CONFIG["warmups"]+CONFIG["repetitions"]):
            order=list(schemas) if i%2==0 else list(reversed(schemas))
            for kind in order:
                target=schemas[kind]
                session.query("START TRANSACTION READ WRITE")
                client,server,returned,checksum=perform(session,statements[kind])
                ensure(returned==0 and session.query(f"SELECT COUNT(*) FROM {quote(target)}")==[str(nrows)],
                       "The temporary INSERT did not produce the expected row count.")
                session.query("ROLLBACK")
                ensure(session.query(f"SELECT COUNT(*) FROM {quote(target)}")==["0"],"Temporary rollback left rows.")
                if i>=CONFIG["warmups"]:
                    output.append(dict(tier="100k",comparison=label,workload="INSERT_5000",variant=kind,
                        round=i-CONFIG["warmups"]+1,sequence=len(output)+1,client_ms=round(client,6),
                        server_ms=round(server,6),rows=nrows,result_sha256=checksum))
        ensure(relative_counts(session)==baseline["exact_counts"],"Protected reference counts differ.")
    finally:
        status=session.close()
        if status or session.errors:
            dump(path/"failure.json",{"exit_code":status,"errors":session.errors})
    ensure(not status and not session.errors,"MySQL write probe failed.")
    csv_out(path/"raw_timings.csv",RAW_FIELDS,output)
    csv_out(path/"summary.csv",SUMMARY_FIELDS,summarize(output))
    dump(path/"inventory.json",{
        "status":"PASS","rows_per_batch":nrows,"temporary_tables":schemas,"index":name,"columns":columns,
        "scope":"InnoDB temporary-table INSERT SELECT without copied FK definitions or durable commit",
        "exact_reference_counts":baseline["exact_counts"], "statements":statements,
        "limitations":"Includes common source-read cost and temporary-table behavior. Excludes durable redo, FK checks and commit cost."
    })


if __name__=="__main__":
    main()
