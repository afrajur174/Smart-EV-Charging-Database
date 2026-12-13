# VoltGrid verification results

We used Python 3.12.10 and a separate MySQL 8.0.44 instance on Windows. The original measurements used MySQL 8.0.46. We kept those timings and repeated the correctness and performance tests separately.

| Check | Result |
| --- | --- |
| Empty schema | All 647 cases passed. The table definitions and row counts matched before and after the run. |
| Pilot load | Both the normal rollback and a deliberate duplicate key error (1062) left the tables empty. |
| Full load | 3,145,336 rows across 32 tables. All 80 validation queries returned zero violations. |
| Reservations | 30,124 fulfilled bookings linked to sessions. The other 10,000 bookings had no session links. |
| Analytical results | All 40 queries passed before and after adding the time index. All 80 TSV outputs matched the original SHA-256 values. |

## Standalone restore

We built [one SQL file](04_SQL/12_Export/README.md) from the current modules and the verified 100k archive. A second fresh server restored all 32 table counts, 41 procedures, ten triggers, two views and 78 indexes. All 40 analytical outputs matched the saved TSVs. All project accounts were locked after import.

Run `python -B 04_SQL/check_evidence.py` to check the query files and recalculate 110 server-time medians from 3,300 recorded measurements without starting MySQL.

## What changed with the time index

We repeated 900 baseline measurements and 2,160 paired read measurements across three database sizes. We also measured 60 inserts of 5,000 rows each on temporary tables. The index added about 2.52 MiB at 100k and raised median server time for an insert batch from 96.300 to 111.969 ms.

At 50k the first W05 comparison missed the 10% minimum for automatic deployment. A separate run after a statistics refresh changed the plan. We kept the first result and left the threshold in place. To check the previously published 78-index configuration, we applied its index separately in the disposable 100k database. The 40 answers still matched. A further 180 measurements tested one, seven and thirty days of data. [Results and plans](04_SQL/11_Performance/README.md)

## A case the old check missed

If one of ten canceled reservations had a session link, the group could pass the old check. Now [VG07-13](04_SQL/09_Queries/analytics/VG07-13.sql) must show zero links for every unfulfilled group and one per fulfilled request. The runner also compares the combined count with an independent query. [Regression tests](04_SQL/09_Queries/test_analytics.py)

## Restricted reporting

A temporary test user with only the analyst role reproduced error 1143 on the original inventory view. The [optional procedure](04_SQL/07_Security/070_analyst_regional_inventory.sql) returned all five regional totals, matching the trusted query. A direct read of the regions table still failed with error 1142. The original analyst account stayed locked.

That optional procedure brings the routine count from 41 to 42. The original export still contains the earlier view setup. The current [security scripts](04_SQL/07_Security/SECURITY_ARCHITECTURE.md) give the locked view owner a default role for the three tables it could already read. On a fresh installation the analyst read the correct totals for two regions, including an empty one. We also tested the view on the full dataset. All five regional totals matched the administrator query. Direct reads of the regions table returned the expected error 1142. We locked the test login again. This is a separate test from the original 45 of 46 checks.

## Two customers, one port

Run from the project root with Python 3.12 and MySQL 8.0 installed. Set the path to the directory containing both `mysql` and `mysqld`. The test creates its own loopback server in the user's temporary directory, installs the current SQL files, loads [two synthetic customers](04_SQL/10_Testing/runtime_fixture.sql) and removes the server after the run. It requires no existing database or credentials.

```sh
python -B 04_SQL/10_Testing/run_runtime.py --mysql-bin "C:/MySQL/bin"
```

A third connection holds the station row until MySQL shows two waiting threads. The test releases the lock and checks the responses, stored reservations, receipts and audit events. An error or a missing waiter fails the run.

Before the fix, InnoDB reported error 1213 in `vg_claim`. Each transaction held its own receipt and waited for the other customer's receipt. We matched the operation parameters and local variables to the `ascii_bin` column in the composite primary key. We kept the transaction and row locks in place.

| Case | Observed on MySQL 8.0.44 |
| --- | --- |
| Same port and time, 20 rounds | One confirmation and one conflict each round |
| Partial overlap on the same port | One confirmation and one conflict |
| Different ports or adjacent slots | Both requests succeeded in each case |
| Same vehicle on two ports | One confirmation and one conflict |
| Same request sent twice | One reservation, one replay with the same ID and timestamp |
| Other customer's booking | Both customers were denied cancellation and only saw their own history |

[Saved results](04_SQL/10_Testing/runtime_results.json) cover 25 simultaneous pairs and 50 matched receipt and audit records, including a cancellation. All eight runtime logins negotiated TLS. The test checks their procedure grants and denied direct access. It exercises booking and reporting with live data. It does not run every business operation under every role.

[Restore sequence](docs/RESTORE.md) · [Original security results](04_SQL/10_Testing/PHASE_5_5_COMPLETION_REPORT.md) · [Reference hashes](04_SQL/09_Queries/evidence/analytics_results.json)
