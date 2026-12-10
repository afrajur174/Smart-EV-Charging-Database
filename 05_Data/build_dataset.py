"""Build deterministic, dependency-ordered VoltGrid INSERT archives."""

import argparse
from datetime import datetime
from decimal import Decimal
import gzip
from hashlib import sha256
import json
from pathlib import Path
import re
from time import perf_counter

from synthetic_model import Network


HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
GENERATED = HERE / "generated"
BATCH = 500


def schema():
    result = {}
    for path in sorted((ROOT / "04_SQL/02_Tables").glob("*.sql")):
        ddl = path.read_text(encoding="utf-8")
        name = re.search(r"CREATE TABLE `voltgrid`\.`(\w+)`", ddl)[1]
        fields = re.findall(r"(?m)^    `(\w+)` ", ddl)
        result[name] = fields
    if len(result)!=32 or sum(map(len,result.values()))!=199:
        raise ValueError("The authoritative table inventory differs from the reviewed baseline.")
    return result


def digest(path):
    with path.open("rb") as infile:
        return sha256_file(infile)


def sha256_file(infile):
    checksum = sha256()
    while block := infile.read(1024*1024):
        checksum.update(block)
    return checksum.hexdigest()


def sql_value(value):
    if value is None:
        return "NULL"
    if isinstance(value, (int,Decimal)):
        return str(value)
    if isinstance(value, bytes):
        return "X'" + value.hex() + "'"
    if isinstance(value, datetime):
        value = value.isoformat(" ")
    if not isinstance(value,str) or any(ch in value for ch in ("\x00","\n","\r","\\")):
        raise ValueError("Unexpected synthetic SQL field.")
    return "'" + value.replace("'","''") + "'"


def prefix(table, columns):
    return "INSERT INTO `voltgrid`.`" + table + "` (" + ",".join(f"`{c}`" for c in columns) + ") VALUES "


class Archive:
    def __init__(self, folder):
        self.folder = folder
        self.schema = schema()
        self.data = {}
        self.file_handles = {}
        self.output = {}
        self.buffers = {}
        for i, (table,columns) in enumerate(self.schema.items(),1):
            filename = f"{i:02}_{table}.sql.gz"
            raw = (folder/filename).open("xb")
            self.file_handles[table] = raw
            self.output[table] = gzip.GzipFile(filename="",fileobj=raw,mode="wb",mtime=0,compresslevel=3)
            self.buffers[table] = []
            self.data[table] = dict(file=filename,rows=0,sql_bytes=0,columns=columns)

    def emit(self, table, *values):
        info = self.data[table]
        if len(values)!=len(info["columns"]):
            raise ValueError(f"Field count differs for {table}.")
        self.buffers[table].append("(" + ",".join(map(sql_value,values)) + ")")
        info["rows"] += 1
        if len(self.buffers[table])==BATCH:
            self.flush(table)

    def flush(self, table):
        fields = self.buffers[table]
        if not fields:
            return
        data = (prefix(table,self.schema[table]) + ",".join(fields) + ";\n").encode("utf-8")
        self.output[table].write(data)
        self.data[table]["sql_bytes"] += len(data)
        fields.clear()

    def close(self):
        for table in self.schema:
            self.flush(table)
            self.output[table].close()
            self.file_handles[table].close()
            item = self.data[table]
            path = self.folder/item["file"]
            item.update(archive_bytes=path.stat().st_size,sha256=digest(path))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tier")
    parser.add_argument("--config",type=Path,default=HERE/"dataset_config.json")
    parser.add_argument("--suffix",default="")
    args = parser.parse_args()
    if not re.fullmatch(r"[A-Za-z0-9_-]+",args.tier+args.suffix):
        raise ValueError("Archive directory name must be a simple label.")
    config = json.loads(args.config.read_text(encoding="utf-8"))
    size = config["tiers"][args.tier]
    if (config["days"]!=365 or len(config["regions"])!=5 or not 0<=config["transfers"]<=config["vehicles"]
            or config["users"]<config["vehicles"]+config["transfers"] or min(size.values())<1
            or size["maintenance"]>365*sum(region["technicians"] for region in config["regions"])):
        raise ValueError("Invalid network, ownership or one-year capacity configuration.")
    folder = GENERATED/(args.tier+args.suffix)
    folder.mkdir(parents=True,exist_ok=False)
    clock = perf_counter()
    archive = Archive(folder)
    try:
        Network(config,archive.emit).generate(size["sessions"],size["maintenance"])
    finally:
        archive.close()
    elapsed = perf_counter()-clock
    manifest = dict(format=1,tier=args.tier,seed=config["seed"],configuration=config,tables=archive.data,
                    generator_sha256={p.name:digest(p) for p in (Path(__file__),HERE/"synthetic_model.py")},
                    generation_seconds=round(elapsed,3))
    (folder/"manifest.json").write_text(json.dumps(manifest,indent=2)+"\n",encoding="utf-8")
    print(f"{args.tier}: {sum(row['rows'] for row in archive.data.values()):,} rows in {elapsed:.2f}s at {folder}",flush=True)


if __name__=="__main__":
    main()
