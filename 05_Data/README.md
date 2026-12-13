# VoltGrid synthetic data generation and loading

All entities, equipment, prices, demand and financial activity are simulated. Shanghai, Beijing, Shenzhen, Nanjing and Hangzhou label fictional regions. The generator uses Python's standard library and the native `mysql.exe` login path. [Configuration](dataset_config.json) [Target specification](DATASET_SPECIFICATION.md) [Synthetic assumptions](SYNTHETIC_ASSUMPTIONS.md)

The reference run retained 3,145,336 rows across 32 tables. Use the instructions below to reproduce archives or to load an explicitly authorized empty target. [Phase 6 completion](PHASE_6_COMPLETION_REPORT.md) [Validation and distributions](DATASET_VALIDATION_REPORT.md)

Phases 8 and 9 benchmarked the verified 10k and 50k archives in dedicated physical schemas beside the 100k reference. Both smaller schemas used the 77-index baseline. The final 100k reference also included the retained optional metering index. [Physical tier inventory](../07_Performance_Results/tier_inventory.csv) [Research results](../07_Performance_Results/PHASE_7_TO_9_REPORT.md)

## Reproduce the archives

Run these from the project root with Python 3.12, the version used for our repeat checks.

```powershell
python.exe -B 05_Data/build_dataset.py pilot
python.exe -B 05_Data/build_dataset.py 10k
python.exe -B 05_Data/build_dataset.py 50k
python.exe -B 05_Data/build_dataset.py 100k
```

Each generated directory contains one gzip INSERT stream per table and a manifest with the exact order, seed, configuration, row counts, SQL byte sizes, archive byte sizes and SHA-256 values. A duplicate run with `--suffix=-repro` can verify byte-for-byte determinism. Existing output directories are protected. Copy the configuration with a distinct tier name and use `--config` for a custom session or maintenance count. Small custom tiers may legitimately have empty tables. An offline one-session check verified that the loader accepts those empty streams. The standard tiers share the network, assignment and calendar setup, with identical charging-session records through the smaller tier's cutoff. Supplemental unfulfilled reservations are generated after each tier's sessions, so their IDs and placement can differ by tier.

## Load and verify

The loader checks the configured server and account (default `voltgrid_dev@localhost`). It requires empty tables for the pilots and initial commit. Follow the [connection and trigger visibility steps](../docs/RESTORE.md) first. Run the loader only during the authorized exclusive data-loading window. It acquires the VoltGrid loader lock and verifies all ten history guards, all 32 InnoDB tables, archive hashes and active FK and unique checks. An administrator session is unnecessary.

```powershell
python.exe -B 05_Data/load_dataset.py pilot pilot
python.exe -B 05_Data/load_dataset.py pilot failure
python.exe -B 05_Data/load_dataset.py 100k commit
```

Both pilot modes preserve the empty baseline. The first runs all validation queries and explicitly rolls back. The second stages the same pilot and intentionally encounters duplicate-key error 1062. Native batch termination then rolls back the transaction. A separate developer connection checks all 32 exact counts after each run. The commit mode requires both recorded proofs for the same generator. [InnoDB bulk INSERT method](https://dev.mysql.com/doc/refman/8.0/en/optimizing-innodb-bulk-data-loading.html) [MySQL transaction controls](https://dev.mysql.com/doc/refman/8.0/en/commit.html)

The commit stays in one DML transaction. The same session validates exact counts, foreign keys and business rules, while a peer connection confirms that staged rows are still invisible. The loader commits only after validation succeeds. It then compares all 32 counts through a separate connection. The execution JSON separates insertion, validation and commit time. A populated tier can be checked again through `python.exe -B 05_Data/load_dataset.py 100k validate`.

If a failure happens before commit, preserve the execution record and wait for rollback to finish. Compare all 32 counts against the original empty baseline before any further attempt. If commit acknowledgement was lost, compare the live counts against the manifest and use the read-only validation mode to reconcile a matching result. A mixed or unexpected result requires investigation. After a confirmed commit, preserve the dataset and use an independently authorized empty restore target for a different tier. The history guards protect existing rows from cleanup. [Restore guide](../docs/RESTORE.md)


For a single SQL import file, follow the [export guide](../04_SQL/12_Export/README.md). For the workload results, see the [benchmark comparisons](../07_Performance_Results/optimization_across_tiers.csv).
