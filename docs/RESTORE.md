# Restore VoltGrid on a separate MySQL instance

For a single import file with data and the final index, use the [course SQL guide](../04_SQL/12_Export/README.md). The steps below reproduce the development and validation sequence. Choose one route per fresh instance.

The SQL uses the schema name `voltgrid` explicitly. Use a new instance with no existing VoltGrid schemas, accounts or roles. The original server was MySQL 8.0.46. We repeated the table, load and query checks on 8.0.44 using Python 3.12.10.

## 1. Check the connection

Use the native MySQL client and a private login path. Keep passwords and login files outside the repository. Run this on the intended instance with the developer account.

```sql
SELECT CURRENT_USER(), @@server_uuid, @@port, VERSION();
```

Set `VOLTGRID_LOGIN_ACCOUNT`, `VOLTGRID_SERVER_UUID`, `VOLTGRID_PORT` and `VOLTGRID_SERVER_VERSION` to the verified values. Set `VOLTGRID_HOST`, `VOLTGRID_USER`, `VOLTGRID_LOGIN_PATH` and optionally `VOLTGRID_MYSQL` to match your client. Leave `VOLTGRID_DATABASE` as `voltgrid`. The standard trigger definer is `vg55_owner@localhost`.

## 2. Install and test the schema

Set `--default-character-set=utf8mb4` on every MySQL client that creates tables, including the first Windows session. Different client encodings can change the recorded CHECK expressions and break the schema comparison.

Use a batch client that handles `DELIMITER` and stops at the first error. DDL can commit independently. Check the inventory before resuming an interrupted setup.

1. As administrator, [create the schema](../04_SQL/01_Database/001_create_database.sql). Use a dedicated developer with schema-scoped permissions for the table definitions, fixture tests, routine creation and data load.
2. As developer, run [the table files](../04_SQL/02_Tables) in filename order. Run `python -B 04_SQL/10_Testing/Phase_5_3/run_tests.py` from the project root while the tables are empty. Expect 647 passes and unchanged row counts.
3. Run [the procedure files](../04_SQL/04_Stored_Procedures) in filename order as developer. As administrator, follow the [fresh security installation](../04_SQL/07_Security/SECURITY_ARCHITECTURE.md#fresh-installation) for the current roles, gateways, views and triggers. Leave the logins locked.
4. Check that the loader sees all ten history triggers. In our isolated test the developer saw zero until the administrator assigned the table-level `TRIGGER` privilege on `audit_logs`, `operation_requests`, `session_charges`, `session_energy_records` and `tariff_versions`. That privilege also permits trigger changes. Use it only for the trusted setup account during the load and remove any temporary grants afterwards.

To reproduce the historical Phase 5.7 build only, use the [two original exports](../04_SQL/12_Export) in order on a separate empty schema instead of steps 2 and 3. These files predate the receipt locking fix and second booking login. The [two-customer test](../VERIFICATION.md#two-customers-one-port) runs independently with its own fixtures.

## 3. Load and verify the data

The loader checks the ten history triggers through `information_schema.TRIGGERS`. On the dedicated test server, the administrator granted the trusted developer `TRIGGER` on the five protected tables so all ten were visible. This privilege allows trigger changes. Keep it away from runtime accounts. Check visibility as the developer before loading.

```sql
SELECT EVENT_OBJECT_TABLE, COUNT(*) AS guards
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'voltgrid'
GROUP BY EVENT_OBJECT_TABLE
ORDER BY EVENT_OBJECT_TABLE;
```

Expect two each for `audit_logs`, `operation_requests`, `session_charges`, `session_energy_records` and `tariff_versions`. If the inventory differs, check the deployment and account before continuing.

From the repository root, use a fresh generated-data directory and keep other writers off the instance. Each pilot must leave all 32 tables empty. The failure pilot expects duplicate-key error 1062. The loader preserves existing run records.

```sh
python -B 05_Data/build_dataset.py pilot
python -B 05_Data/load_dataset.py pilot pilot
python -B 05_Data/load_dataset.py pilot failure
python -B 05_Data/build_dataset.py 100k
python -B 05_Data/load_dataset.py 100k commit
python -B 05_Data/load_dataset.py 100k validate
python -B 04_SQL/09_Queries/run_analytics.py --output 05_Data/generated/analytics-before
```

Expect 3,145,336 rows, 80 checks with zero violations and 40 query results. Keep the 100k manifest and load record together. The analytics runner verifies both. Use a new output directory for every run to preserve the original evidence.

## 4. Optional checks

For [three-tier timing tests](../04_SQL/11_Performance/README.md), start with 77 indexes and let the benchmark deployment step add the index. For a shorter correctness check, apply the [daily meter index](../04_SQL/11_Performance/02_retain_daily_meter_index.sql) once. Repeat the analytics command with `--output 05_Data/generated/analytics-after` and compare each `output_sha256` in the two `evidence/analytics_results.json` files. The index count rises from 77 to 78.

For restricted reporting, the administrator can review and install the [optional procedure](../04_SQL/07_Security/070_analyst_regional_inventory.sql) once. An authorized test account with the analyst role can then run `CALL voltgrid.vg55_regional_inventory();`. Keep the original runtime logins locked. [Verification details](../VERIFICATION.md)
