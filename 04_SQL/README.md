# VoltGrid SQL

For a single file with all data, see the [SQL import guide](12_Export/README.md). For the staged installation below, use a dedicated MySQL instance with an empty `voltgrid` schema. The [restore guide](../docs/RESTORE.md) covers account checks and the load sequence.

| Step | Files | Expected result |
| --- | --- | --- |
| 1 | [Create the schema](01_Database/001_create_database.sql), then run the files in [02_Tables](02_Tables) in filename order | 32 empty InnoDB tables |
| 2 | [Run the schema tests](10_Testing/Phase_5_3/run_tests.py) | 647 cases, no retained rows |
| 3 | [Stored procedures](04_Stored_Procedures) in filename order, then the [current security and trigger steps](07_Security/SECURITY_ARCHITECTURE.md#fresh-installation) | 41 procedures, ten triggers and two views |
| 4 | [Generate and load data](../05_Data/README.md) | Two pilot rollbacks, followed by a verified 100k load |
| 5 | [Run the analytical queries](09_Queries/run_analytics.py) | 40 result files and independent checks |

The two numbered SQL files in [12_Export](12_Export) preserve Phase 5.7. They predate the concurrency and role changes. Use the numbered steps above for the current version. To test booking and permissions on a temporary server, follow [the runtime instructions](../VERIFICATION.md#two-customers-one-port).

## Quick checks

Run these commands from the repository root. These checks use local files only.

```sh
python -B 04_SQL/10_Testing/Phase_5_3/run_tests.py --prepare
python -B 04_SQL/09_Queries/test_analytics.py
python -B 04_SQL/check_evidence.py
```

For a live schema test, omit `--prepare` at step 2. The [six metadata checks](10_Testing) run before and after the test cases. The runner stops if any verifier is missing or duplicated.

## After the reference load

The [daily time index](11_Performance/02_retain_daily_meter_index.sql) adds one index to the initial 77. The [analyst procedure](07_Security/070_analyst_regional_inventory.sql) is an optional, separate change for restricted regional reporting. See [the verification notes](../VERIFICATION.md) for results and limitations.
