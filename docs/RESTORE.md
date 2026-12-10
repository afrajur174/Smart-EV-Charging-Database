# Set up and restore VoltGrid

Use MySQL Community Server 8.0.46 on an authorized empty target. The canonical SQL names the `voltgrid` schema explicitly. Check the target and availability of the schema and account names first. Use an administrator and a dedicated schema-scoped developer with private MySQL client authentication.

1. Have the administrator run [schema creation](../04_SQL/01_Database/001_create_database.sql) and provision a developer with `SELECT, INSERT, UPDATE, CREATE, REFERENCES, INDEX, CREATE ROUTINE, EXECUTE` on the target schema.
2. Have the developer run [tables and legacy procedures](../04_SQL/12_Export/01_tables_and_legacy.sql) through a MySQL batch client that handles `DELIMITER` and stops on errors.
3. Have the administrator run [security and stored objects](../04_SQL/12_Export/02_admin_security.sql). It installs scoped grants, locked principals, gateways, views and triggers.
4. Generate the 100k tier with `python -B 05_Data/build_dataset.py 100k`. Check the stream hashes in the generated manifest. Expand and load the INSERT streams in manifest order with session UTC, active FK and unique checks, and a single DML transaction. The full university archive includes an offline data assembly utility.
5. Have the developer run the [retained index script](../04_SQL/11_Performance/02_retain_daily_meter_index.sql).

Expect 32 tables, 199 columns, 41 procedures, 43 foreign keys, 176 enforced CHECKs, 78 indexes, ten triggers and two views. The reference has 3,145,336 rows, 100,000 sessions and 384,515 meter readings. A complete empty-schema restoration on the same server passed 80 integrity checks and matched all five [regional reconciliation rows](../04_SQL/09_Queries/evidence/outputs/VG07-28.tsv).

MySQL DDL can commit independently. If setup fails, review the destination inventory before resuming. [MySQL implicit commits](https://dev.mysql.com/doc/refman/8.0/en/implicit-commit.html)
