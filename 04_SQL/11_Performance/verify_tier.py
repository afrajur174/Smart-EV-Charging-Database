"""Verify the independently restored VoltGrid table definitions and tier distributions."""

import argparse
from hashlib import sha256
import json

from benchmark import CONFIG, ROOT, RESULTS, SCHEMA, Session, check_expected_tier, dump, ensure, grab_inventory, identity, quote
from dataset_validation import distributions
from verify_reference import predicates


def verify(tier, post_experiment=False):
    folder = RESULTS / "tier_restores"
    restoration = json.loads((folder / (tier + ".json")).read_text(encoding="utf-8"))
    ensure(restoration["status"] == "PASS" and restoration["exit_code"] == 0
           and len(restoration["checks"]) == 80 and not any(restoration["checks"].values()),
           "The physical tier has no accepted restore.")
    impl = json.loads((ROOT / "04_SQL/12_Export/FINAL_IMPLEMENTATION_MANIFEST.json").read_text(encoding="utf-8"))
    original = (ROOT / impl["verification_folder"] / "after-show-create-tables.txt").read_bytes()
    original = original.replace(b"\r\r\n", b"\r\n")
    ensure(sha256(original).hexdigest() == impl["table_definition_sha256"], "The archived DDL changed.")
    baseline = json.loads((RESULTS / "baseline/100k/inventory.json").read_text(encoding="utf-8"))
    reference = json.loads((ROOT / "05_Data/generated" / tier / "manifest.json").read_text(encoding="utf-8"))
    session = Session()
    try:
        identity(session, tier)
        session.query("START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY")
        inventory = grab_inventory(session)
        ensure(inventory["indexes"] == baseline["indexes"], "Physical index definitions differ.")
        checked = check_expected_tier(session, tier)
        native = []
        for table in SCHEMA:
            native.extend(session.query(f"SHOW CREATE TABLE {quote(table)}"))
        historical = original.decode("utf-8")
        exact_ddl = native == historical.splitlines()
        check_rendering = {}
        if post_experiment:
            check_rendering = predicates(historical, "\n".join(native), session)
        else:
            ensure(exact_ddl, "The restored native table DDL differs from the Phase 5.7 baseline.")
        data = {section: [row.split("\t") for row in session.query(sql)]
                for section, sql in distributions().items()}
        regions = {code: (int(sites), int(ports)) for code, sites, ports, _ in data["regions"]}
        region_config = reference["configuration"]["regions"]
        expected = {row["code"]: (sum(row["classes"]), sum(n * size for n, size in zip(row["classes"], (2, 3, 4, 6), strict=True)))
                    for row in region_config}
        ensure(regions == expected, "Regional station or port totals differ.")
        ensure(sum(int(row[3]) for row in data["regions"]) == checked["exact_counts"]["charging_sessions"],
               "Regional session counts do not balance.")
        technicians = {code: int(n) for code, n in data["technicians"]}
        ensure(technicians == {row["code"]: row["technicians"] for row in region_config},
               "Regional technician counts differ.")
        session.query("ROLLBACK")
    finally:
        code = session.close()
    ensure(not code and not session.errors, "Verification session failed.")
    suffix = "-post-experiment.json" if post_experiment else "-verified.json"
    dump(folder / (tier + suffix), {"status": "PASS", "schema": CONFIG["tiers"][tier], **checked,
         "original_definition_sha256": impl["table_definition_sha256"], "native_ddl_lines_match": exact_ddl,
         "verified_check_rendering_changes": check_rendering,
         "indexes_match": 77, "checks_passed_at_restore": 80, "distributions": data, "storage": inventory["storage"]})
    print(f"{tier} verified table definitions, all 77 indexes and distributions.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tier", choices=("10k", "50k"))
    parser.add_argument("--post-experiment", action="store_true")
    args = parser.parse_args()
    verify(args.tier, args.post_experiment)
