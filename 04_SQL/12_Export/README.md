# Import VoltGrid from one SQL file

`VoltGrid.sql` contains the schema, synthetic data, procedures, locked roles and logins, views, triggers, final time index and three read-only demonstration queries. If you already have the SQL file, go directly to the import step.

## Build from the repository

Use Python 3.12 from the repository root. The first command generates the data. Skip it if the 100k archive and its manifest already exist. The second checks the hashes and writes a new file. Keep the large output outside the repository.

```sh
python -B 05_Data/build_dataset.py 100k
python -B 04_SQL/12_Export/build_course_sql.py ../VoltGrid.sql
```

## Import on a fresh instance

Use a **new, dedicated MySQL 8.0 instance** with no `voltgrid` schema or `vg55_` accounts or roles. Close other writers. This file creates server-level roles and locked accounts, so the import needs a database administrator. It contains no login passwords. Never use a production or shared server.

Extract the ZIP if needed. Open Windows Command Prompt in the folder containing `VoltGrid.sql`. Use the address and port of your dedicated instance. The command prompts for the administrator password.

```bat
mysql --protocol=TCP --host=127.0.0.1 --port=3306 --user=root --password --default-character-set=utf8mb4 < VoltGrid.sql
```

Do not add `--force`. Stop at the first error. Schema and account changes can commit separately, so start any retry on a fresh instance. The inserts use a single transaction with foreign keys and unique checks enabled.

## Check the result

- 32 tables, 41 procedures, 10 triggers, two views and 78 indexes.
- 3,145,336 rows, including 100,000 session attempts.
- The last three result sets show 30,124 fulfilled bookings, a first charge of 41.72 CNY and session counts of 277, 1,832 and 8,179 over one, seven and thirty days.

Open [demo.sql](../11_Performance/demo.sql) in Workbench to repeat the demonstration. The [full validation workflow](../../docs/RESTORE.md) uses a separate empty instance because its loader creates its own run records.

## Earlier exports

`01_tables_and_legacy.sql`, `02_admin_security.sql` and the Phase 5.7 manifest describe the original build. Their source hashes refer to that revision. The current builder reads the individual SQL modules, including the receipt and analyst fixes. Never combine the two installation routes.
