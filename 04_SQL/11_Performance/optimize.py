"""Compare single VoltGrid candidates with paired warm-cache controls."""

import argparse
import json
import random
import sys

from benchmark import (
    CONFIG, RESULTS, RAW_FIELDS, SUMMARY_FIELDS, Session, csv_out, dump, ensure, grab_inventory,
    identity, perform, plans, query_for, quote, relative_counts, rewritten, summarize,
)


def metadata_keys(inventory):
    catalog = {}
    for row in inventory["indexes"]:
        catalog.setdefault(tuple(row[:2]), []).append(row)
    return catalog


def measure_pair(session, tier, label, workload, control_sql, candidate_sql, expected, directory, index_trial):
    variants = {
        "control": (control_sql, "off"),
        "candidate": (candidate_sql, "on" if index_trial else "off"),
    }
    measurements = []
    plan_folder = directory / "plans"
    plan_folder.mkdir(parents=True, exist_ok=True)
    rounds = CONFIG["warmups"] + CONFIG["repetitions"]
    sequence = ["control","candidate"]
    rng = random.Random(f"570610/{tier}/{label}/{workload}")
    order = []
    for _ in range(rounds//2):
        order.extend([tuple(sequence), tuple(reversed(sequence))])
    if rounds%2:
        order.append(tuple(sequence))
    # Alternate the order within every adjacent round pair. A seeded flip
    # counterbalances the first participant across comparisons.
    if rng.randrange(2):
        order = [tuple(reversed(pair)) for pair in order]
    for i,pair in enumerate(order,1):
        for variant in pair:
            sql,switch = variants[variant]
            session.query(f"SET SESSION optimizer_switch='use_invisible_indexes={switch}'")
            client,server,n,digest = perform(session,sql)
            ensure(n==expected["result_rows"] and digest==expected["result_sha256"],
                   f"Result changed in {label} {workload} {variant}.")
            if i>CONFIG["warmups"]:
                measurements.append(dict(tier=tier,comparison=label,workload=workload,variant=variant,
                    round=i-CONFIG["warmups"],sequence=len(measurements)+1,client_ms=round(client,6),
                    server_ms=round(server,6),rows=n,result_sha256=digest))
    for variant,(sql,switch) in variants.items():
        session.query(f"SET SESSION optimizer_switch='use_invisible_indexes={switch}'")
        plans(session,plan_folder,sql,f"{workload}.{variant}")
    session.query("SET SESSION optimizer_switch='use_invisible_indexes=off'")
    return measurements


def compare(session, tier, label, workloads, hypothesis, baseline, directory, index=None):
    before=grab_inventory(session)
    original=metadata_keys(before)
    expected=metadata_keys(baseline)
    ensure(original==expected,"The schema differs from the recorded baseline index inventory.")
    raw=[]
    candidate=None
    created=False
    during=before
    if index:
        table,name,columns=index
        candidate=(table,name)
        ensure(name.startswith("ix_vg09_") and candidate not in original,
               "Index candidate conflicts with a prior object.")
        equivalent = [key for key, items in original.items()
                      if key[0]==table and [row[4] for row in items][:len(columns)]==columns]
        ensure(not equivalent, f"Candidate is redundant with a present left prefix: {equivalent}")
        statement = f"CREATE INDEX {quote(name)} ON {quote(table)} ({','.join(map(quote,columns))}) INVISIBLE"
        (directory/"candidate.sql").write_text(statement+";\n",encoding="utf-8")
    try:
        if index:
            session.query(statement)
            created=True
            during=grab_inventory(session)
            active=metadata_keys(during)
            ensure(set(active)==set(original)|{candidate} and active[candidate][0][-1]=="NO"
                   and all(active[key]==value for key,value in original.items()),
                   "Unexpected baseline index change after creation.")
        session.query("START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY")
        for workload in workloads:
            control=query_for(workload)
            alternative=control if index else rewritten(label)
            raw.extend(measure_pair(session,tier,label,workload,control,alternative,
                       baseline["workloads"][workload],directory,index is not None))
            if label=="I01" and workload=="W05":
                raw.extend(measure_pair(session,tier,"I01R","W04",query_for("W04"),rewritten("R01"),
                           baseline["workloads"]["W04"],directory/"combined",True))
        session.query("ROLLBACK")
    finally:
        if created:
            if session.process.poll() is None:
                try:
                    session.query("ROLLBACK")
                except RuntimeError:
                    session.close()
            # A dedicated CLI may exit on an unexpected statement error.
            # Reconnect independently to remove only the test-created index.
            cleaner=Session()
            try:
                identity(cleaner,tier)
                active=metadata_keys(grab_inventory(cleaner))
                if candidate in active:
                    ensure(set(active)==set(original)|{candidate} and all(active[key]==value for key,value in original.items()),
                           "Unrecognized inventory. Refusing candidate cleanup.")
                    cleaner.query(f"DROP INDEX {quote(name)} ON {quote(table)}")
                ensure(metadata_keys(grab_inventory(cleaner))==original,"Candidate cleanup differs from the baseline.")
            finally:
                cleanup_exit=cleaner.close()
            ensure(not cleanup_exit and not cleaner.errors,"Native cleanup failed.")
    csv_out(directory/"raw_timings.csv",RAW_FIELDS,raw)
    csv_out(directory/"summary.csv",SUMMARY_FIELDS,summarize(raw))
    dump(directory/"inventory.json",{"status":"PASS","hypothesis":hypothesis,"candidate":index,
                                     "before":before,"during":during,"both_results_match_baseline":True,
                                     "restored_baseline_index_definitions":True})


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("tier",choices=CONFIG["tiers"])
    p.add_argument("--only",nargs="+",choices=[item[0] for kind in ("indexes","rewrites") for item in CONFIG[kind]])
    opt=p.parse_args()
    base=RESULTS/"baseline"/opt.tier
    ensure(json.loads((base/"status.json").read_text(encoding="utf-8"))["status"]=="PASS",
           "Matching physical-tier baseline evidence is required.")
    baseline=json.loads((base/"inventory.json").read_text(encoding="utf-8"))
    candidates = {label:([workload],hypothesis,None) for label,workload,hypothesis in CONFIG["rewrites"]}
    candidates.update({label:(workloads,hypothesis,(table,name,columns))
                       for label,table,name,columns,workloads,hypothesis in CONFIG["indexes"]})
    reports=RESULTS/"optimization"/opt.tier
    reports.mkdir(parents=True,exist_ok=True)
    failures={}
    for label in (opt.only or candidates):
        directory=reports/label
        directory.mkdir(exist_ok=False)
        session=Session()
        try:
            identity(session,opt.tier)
            ensure(relative_counts(session)==baseline["exact_counts"],"Dataset row counts differ.")
            compare(session,opt.tier,label,*candidates[label][:2],baseline,directory,candidates[label][2])
            ensure(relative_counts(session)==baseline["exact_counts"],"Dataset row counts changed.")
            print(f"{opt.tier} {label} PASS",flush=True)
        except (OSError,RuntimeError,ValueError) as exc:
            failures[label]=str(exc)
            print(f"{opt.tier} {label} FAIL {exc}",flush=True)
        finally:
            exit_code=session.close()
            if exit_code or session.errors or label in failures:
                dump(directory/"failure.json",{"error":failures.get(label),"exit":exit_code,"stderr":session.errors})
                failures.setdefault(label,"Native session failed.")
    if failures:
        sys.exit(1)


if __name__=="__main__":
    main()
