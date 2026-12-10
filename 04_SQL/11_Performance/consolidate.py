"""Reconcile all approved physical-tier benchmark evidence and export combined tables."""

import csv
from hashlib import sha256
import json

from benchmark import CONFIG, ROOT, RESULTS, WORKLOADS, csv_out, ensure

TIERS = ("10k", "50k", "100k")


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def rows(path):
    with path.open(newline="", encoding="utf-8") as stream:
        return list(csv.DictReader(stream))


def base_data(tier):
    directory = RESULTS / "baseline" / tier
    state = read(directory / "status.json")
    inventory = read(directory / "inventory.json")
    records = rows(directory / "raw_timings.csv")
    ensure(state["status"] == "PASS" and len(records) == 300, f"Baseline incomplete for {tier}.")
    ensure(len(list((directory / "plans").glob("*.txt"))) == 20, f"Plan evidence is incomplete for {tier}.")
    for label, result in inventory["workloads"].items():
        selected = [r for r in records if r["workload"] == label]
        ensure(len(selected) == 30 and {int(r["round"]) for r in selected} == set(range(1, 31)),
               f"Missing measured repetitions for {tier} {label}.")
        ensure(all(r["result_sha256"] == result["result_sha256"] and int(r["rows"]) == result["result_rows"]
                   for r in selected), f"Baseline result changed for {tier} {label}.")
        if tier!="100k":
            validation = result["validation"]
            ensure(float(validation["expected"]) == float(validation["observed"]),
                   f"Independent business validation differs for {tier} {label}.")
    return directory, inventory


def tier_profile(tier, baseline):
    path = ROOT / "05_Data/generated" / tier / "manifest.json"
    archive = read(path)
    counts = baseline["exact_counts"]
    ensure({n: t["rows"] for n, t in archive["tables"].items()} == counts,
           f"Actual counts differ from the archive for {tier}.")
    if tier == "100k":
        distributions = read(path.with_name("load_commit.json"))["distributions"]
    else:
        proof = read(RESULTS / "tier_restores" / (tier+"-verified.json"))
        ensure(proof["status"] == "PASS" and proof["exact_counts"] == counts and proof["native_ddl_lines_match"]
               and proof["indexes_match"] == 77, f"Definition and physical tier proof missing for {tier}.")
        distributions = proof["distributions"]
    allocated = sum(int(data) + int(index) for _,data,index in baseline["storage"])
    return {
        "tier":tier, "schema":CONFIG["tiers"][tier], "stations":counts["stations"], "ports":counts["charging_ports"],
        "sessions":counts["charging_sessions"], "meter_readings":counts["session_energy_records"],
        "reservations":counts["reservations"], "payments":counts["payments"], "refunds":counts["refunds"],
        "maintenance_tasks":counts["maintenance_tasks"], "total_rows":sum(counts.values()),
        "gzip_bytes":sum(t["archive_bytes"] for t in archive["tables"].values()),
        "baseline_allocated_bytes":allocated, "baseline_indexes":77, "table_count":len(counts),
        "archive_manifest_sha256":sha256(path.read_bytes()).hexdigest(),
    }, distributions


def compare_data(tier, baseline):
    out = []
    expected_results = baseline["workloads"]
    folder = RESULTS / "optimization" / tier
    for summary in sorted(folder.glob("*/summary.csv")):
        if summary.parent.name.endswith("-write-probe"):
            continue
        grouped = {}
        for row in rows(summary):
            key = row["comparison"], row["workload"]
            grouped.setdefault(key, {})[row["variant"]] = row
        raw = rows(summary.with_name("raw_timings.csv"))
        for (label, work), pair in sorted(grouped.items()):
            expected = expected_results[work]
            current = {}
            for variant in ("control", "candidate"):
                selected = [r for r in raw if r["comparison"] == label and r["workload"] == work and r["variant"] == variant]
                ensure(len(selected) == 30 and {int(r["round"]) for r in selected} == set(range(1, 31)),
                       f"Missing repetitions in {tier} {label} {work} {variant}.")
                ensure(all(r["result_sha256"] == expected["result_sha256"] and int(r["rows"]) == expected["result_rows"]
                           for r in selected), f"Read equivalence failed in {tier} {label} {work} {variant}.")
                for metric in ("server_median_ms","server_iqr_ms","server_p95_ms","client_median_ms","client_iqr_ms","client_p95_ms"):
                    current[f"{metric.removesuffix('_ms')}_{variant}_ms"] = float(pair[variant][metric])
            control = current["server_median_control_ms"]
            candidate = current["server_median_candidate_ms"]
            out.append(dict(tier=tier, comparison=label, workload=work,
                            server_control_ms=control, server_candidate_ms=candidate,
                            median_improvement_pct=round(100*(control-candidate)/control,4), speedup=round(control/candidate,4),
                            **{k: v for k,v in current.items() if k not in ("server_median_control_ms","server_median_candidate_ms")},
                            result_rows=expected["result_rows"], result_sha256=expected["result_sha256"]))
    ensure(len(out) == 12, f"Expected 12 complete paired comparisons for {tier}.")
    if tier!="100k":
        path = folder / "comparisons.csv"
        csv_out(path, list(out[0]), out)
    return out


def main():
    baseline_data = {tier:base_data(tier) for tier in TIERS}
    for workload in WORKLOADS:
        variants = [(directory/"plans"/(workload+".sql")).read_bytes() for directory, _ in baseline_data.values()]
        ensure(len(set(variants)) == 1, f"SQL parameters or source differ between tiers for {workload}.")
    expected_sessions = {"10k": 10000, "50k": 50000, "100k": 100000}
    profile, data, combined, base_summary, allocation = [], {}, [], [], []
    for tier, (directory, baseline) in baseline_data.items():
        tier_details, data[tier] = tier_profile(tier, baseline)
        ensure(tier_details["sessions"] == expected_sessions[tier], "A physical tier has the wrong scale.")
        profile.append(tier_details)
        base_summary.extend(rows(directory/"summary.csv"))
        combined.extend(compare_data(tier, baseline))
        storage = read(RESULTS/"optimization"/tier/"storage_refresh.json")
        ensure(storage["status"] == "PASS" and storage["final_index_count"] == 77
               and len(storage["candidates"]) == 7, f"Missing storage evidence for {tier}.")
        for label, stats in storage["candidates"].items():
            n = stats["secondary_index_delta_bytes"]
            allocation.append({"tier":tier, "index_id":label, "table":stats["table"], "index_name":stats["index"],
                               "columns":",".join(stats["columns"]), "change_bytes":n, "change_mib":n/1048576})
    expected_comparisons={(row["comparison"],row["workload"]) for row in combined if row["tier"]=="100k"}
    for tier in TIERS:
        ensure({(row["comparison"],row["workload"]) for row in combined if row["tier"]==tier}==expected_comparisons,
               "Tier comparison coverage differs.")
    for filename, result in (("tier_inventory.csv",profile), ("baseline_across_tiers.csv",base_summary),
                             ("optimization_across_tiers.csv",combined), ("index_storage_comparison.csv",allocation)):
        csv_out(RESULTS/filename, list(result[0]), result)
    (RESULTS/"tier_distributions.json").write_text(json.dumps(data,indent=2)+"\n",encoding="utf-8")
    print("Verified and consolidated 900 baseline timings, 2,160 comparison timings and 21 allocation estimates.")


if __name__ == "__main__":
    main()
