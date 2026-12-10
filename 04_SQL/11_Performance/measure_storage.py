"""Measure allocation estimates after statistics refresh for each optional index."""

import argparse
import json

from benchmark import CONFIG, RESULTS, Session, dump, ensure, grab_inventory, identity, quote, relative_counts
from optimize import metadata_keys


def allocation(session, table):
    session.query("SET SESSION information_schema_stats_expiry=0")
    rows = session.query(f"""SELECT DATA_LENGTH,INDEX_LENGTH FROM information_schema.TABLES
                          WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='{table}'""")
    one, = rows
    data,index = map(int, one.split("\t"))
    return {"data_length_bytes":data, "secondary_index_length_bytes":index}


def analyze(session, table):
    rows = session.query(f"ANALYZE TABLE {quote(table)}")
    ensure(any(row.endswith("\tstatus\tOK") for row in rows), "InnoDB statistics refresh failed.")
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tier", nargs="?", default="100k", choices=CONFIG["tiers"])
    tier = parser.parse_args().tier
    base = RESULTS/"baseline"/tier/"inventory.json"
    baseline = json.loads(base.read_text(encoding="utf-8"))
    original = metadata_keys(baseline)
    evidence = RESULTS/"optimization"/tier/"storage_refresh.json"
    ensure(not evidence.exists(), "Preserve the existing storage evidence.")
    result = {}
    for label,table,name,columns,_,_ in CONFIG["indexes"]:
        session = Session()
        created = False
        current = (table,name)
        try:
            identity(session,tier)
            ensure(metadata_keys(grab_inventory(session))==original,"Protected baseline differs.")
            before_msg = analyze(session,table)
            before = allocation(session,table)
            session.query(f"CREATE INDEX {quote(name)} ON {quote(table)} ({','.join(map(quote,columns))}) INVISIBLE")
            created = True
            during_msg = analyze(session,table)
            during = allocation(session,table)
            now = metadata_keys(grab_inventory(session))
            ensure(set(now)==set(original)|{current} and all(now[k]==v for k,v in original.items()),
                   "Unexpected integrity index change.")
        finally:
            exit_code = session.close()
            if created:
                clean = Session()
                try:
                    identity(clean,tier)
                    now = metadata_keys(grab_inventory(clean))
                    ensure(set(now)==set(original)|{current} and all(now[k]==v for k,v in original.items()),
                           "Unexpected index inventory when preparing cleanup.")
                    clean.query(f"DROP INDEX {quote(name)} ON {quote(table)}")
                    after_msg = analyze(clean,table)
                    after = allocation(clean,table)
                    ensure(metadata_keys(grab_inventory(clean))==original,"Unexpected cleanup inventory.")
                finally:
                    cleanup_code = clean.close()
                ensure(not cleanup_code and not clean.errors,"Native storage cleanup did not complete.")
        ensure(not exit_code and not session.errors,"Native storage diagnostic error.")
        byte_change = during["secondary_index_length_bytes"]-before["secondary_index_length_bytes"]
        result[label] = {"table":table,"index":name,"columns":columns,"before":before,"during":during,"after":after,
                         "secondary_index_delta_bytes":byte_change,"analyze_messages":[before_msg,during_msg,after_msg]}
        print(f"{label} {byte_change:+,} bytes estimated allocation difference",flush=True)
    final = Session()
    try:
        identity(final,tier)
        ensure(relative_counts(final)==baseline["exact_counts"],"Reference counts changed.")
        ensure(metadata_keys(grab_inventory(final))==original,"Reference index definitions changed.")
    finally:
        exit_code = final.close()
    ensure(not exit_code and not final.errors,"Native final storage verification failed.")
    dump(evidence,{"status":"PASS","method":"Table-level InnoDB INDEX_LENGTH after ANALYZE TABLE in a separate diagnostic run",
                   "note":"Allocated length estimate. Statistics refreshed outside all read-timing runs.",
                   "candidates":result,"final_index_count":len(original)})


if __name__=="__main__":
    main()
