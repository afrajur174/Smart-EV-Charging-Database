# VoltGrid SQL

Use a dedicated MySQL instance with an empty `voltgrid` schema. The [restore guide](../docs/RESTORE.md) covers account checks and the load sequence.

| Step | Files | Expected result |
| --- | --- | --- |
| 1 | [Create the schema](01_Database/001_create_database.sql), then run the files in [02_Tables](02_Tables) in filename order | 32 empty InnoDB tables |
| 2 | [Run the schema tests](10_Testing/Phase_5_3/run_tests.py) | 647 cases, no retained rows |
| 3 | [Stored procedures](04_Stored_Procedures) in filename order, then [security setup](12_Export/02_admin_security.sql) as administrator | 41 procedures, ten triggers and two views |
| 4 | [Generate and load data](../05_Data/README.md) | Two pilot rollbacks, followed by a verified 100k load |
| 5 | [Run the analytical queries](09_Queries/run_analytics.py) | 40 result files and independent checks |

The [combined export](12_Export/01_tables_and_legacy.sql) includes both tables and procedures. Use it only if you skip the table-only tests. Running the export after step 1 would create the tables twice.

## Quick checks

Run these commands from the repository root. Neither one needs a running database.

```sh
python -B 04_SQL/10_Testing/Phase_5_3/run_tests.py --prepare
python -B 04_SQL/09_Queries/test_analytics.py
```

For a live schema test, omit `--prepare` at step 2. The [six metadata checks](10_Testing) run before and after the test cases. The runner stops if any verifier is missing or duplicated.

## After the reference load

The [daily time index](11_Performance/02_retain_daily_meter_index.sql) adds one index to the initial 77. The [analyst procedure](07_Security/070_analyst_regional_inventory.sql) is an optional, separate change for restricted regional reporting. See [the verification notes](../VERIFICATION.md) for results and limitations.
