"""Restore a 10k or 50k immutable archive into its separately provisioned benchmark schema."""

import argparse
import gzip
import json
from pathlib import Path
from time import perf_counter

from benchmark import CONFIG, ROOT, RESULTS, Session, SCHEMA, ensure, identity, quote, relative_counts, grab_inventory, dump
from load_dataset import manifest_for
from dataset_validation import checks

DDL = ROOT/"04_SQL/02_Tables"
REQUIRED = {"PRIMARY KEY":32, "UNIQUE":17, "FOREIGN KEY":43, "CHECK":176}


def expected_objects(target):
    files = sorted(DDL.glob("[0-9][0-9]_[0-9][0-9]_*.sql"))
    ensure(len(files)==32, "Expected 32 authoritative table definitions.")
    sources = []
    marker = quote("voltgrid")+"."
    qualified = quote(target)+"."
    for path in files:
        sql = path.read_text(encoding="utf-8")
        sql = "\n".join(line for line in sql.splitlines() if not line.lstrip().startswith("--")).strip()
        ensure(sql.count(";")==1 and sql.startswith("CREATE TABLE "+marker) and sql.endswith(";"),
               "Unexpected table DDL "+path.name)
        ensure(all(token.upper() not in sql.upper() for token in ("DROP TABLE", "SET GLOBAL", "IF NOT EXISTS")),
               "DDL contains an out-of-scope operation")
        sources.append(sql.replace(marker,qualified))
    return sources


def constraints(session):
    rows = session.query("""SELECT CONSTRAINT_TYPE,COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA=DATABASE() AND ENFORCED='YES' GROUP BY CONSTRAINT_TYPE""")
    return {kind:int(count) for kind,count in (line.split("\t") for line in rows)}


def restore(tier):
    target = CONFIG["tiers"][tier]
    directory = RESULTS/"tier_restores"
    directory.mkdir(exist_ok=True)
    evidence = directory/(tier+".json")
    ensure(not evidence.exists(),"Preserve and review the earlier attempt before another restore.")
    source_dir,manifest=manifest_for(tier)
    expected={name:row["rows"] for name,row in manifest["tables"].items()}
    current={key:0 for key in expected}
    baseline_live=json.loads((RESULTS/"baseline/100k/inventory.json").read_text(encoding="utf-8"))
    ddl=expected_objects(target)
    session=Session()
    status={"schema":target,"checks":{},"tables_created":0,"commit_started":False}
    try:
        identity(session,tier)
        ensure(session.query("SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE()")==["0"],
               "Research schema must be empty.")
        ensure(session.query("SELECT GET_LOCK(CONCAT(DATABASE(),'.restore'),0)") == ["1"], "Competing restore")
        clock=perf_counter()
        for sql in ddl:
            ensure(session.query(sql)==[],"Unexpected result applying benchmark DDL.")
            status["tables_created"]+=1
        inv=grab_inventory(session)
        ensure(inv["indexes"]==baseline_live["indexes"],"The restored indexes differ from the baseline.")
        ensure(constraints(session)==REQUIRED,"The restored constraint inventory differs.")
        ensure(session.query("""SELECT COUNT(*) FROM information_schema.REFERENTIAL_CONSTRAINTS
            WHERE CONSTRAINT_SCHEMA=DATABASE() AND UNIQUE_CONSTRAINT_SCHEMA<>DATABASE()""")==["0"],
               "A benchmark FK references another schema.")
        status["ddl_seconds"]=perf_counter()-clock
        status["constraints"]=constraints(session)
        session.query("START TRANSACTION READ WRITE")
        clock=perf_counter()
        for table,item in manifest["tables"].items():
            old=b"INSERT INTO "+(quote("voltgrid")+"."+quote(table)+" ").encode()
            new=b"INSERT INTO "+(quote(target)+"."+quote(table)+" ").encode()
            with gzip.open(source_dir/item["file"],"rb") as stream:
                for line in stream:
                    ensure(line.startswith(old) and line.endswith(b";\n") and line.count(b";")==1,
                           "Archive contains an unexpected SQL statement.")
                    session.send(new+line[len(old):])
        ensure(session.query("SELECT 'TIER_STAGED'")==["TIER_STAGED"],"The dataset was not staged.")
        status["insertion_seconds"]=perf_counter()-clock
        ensure(relative_counts(session)==expected,"Restored row counts differ from the manifest.")
        clock=perf_counter()
        for label,sql in checks(SCHEMA):
            value,=session.query(sql)
            status["checks"][label]=int(value)
        ensure(len(status["checks"])==80 and not any(status["checks"].values()), "Restored dataset failed SQL validation.")
        status["validation_seconds"]=perf_counter()-clock
        status["commit_started"]=True
        session.query("COMMIT")
        current=relative_counts(session)
        ensure(current==expected,"Unexpected post-commit row counts.")
        status.update(status="PASS",exact_counts=current,storage=grab_inventory(session)["storage"])
    except BaseException as exc:
        status.update(status="FAIL",error=str(exc))
        raise
    finally:
        code=session.close()
        status.update(exit_code=code,errors=session.errors)
        dump(evidence,status)


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tier",choices=("10k","50k"))
    restore(parser.parse_args().tier)
