# Checking the reference data

We used Python 3.12.10 and a separate MySQL 8.0.44 instance on Windows. The original measurements used MySQL 8.0.46. We kept those timings and reran the correctness checks.

| Check | Result |
| --- | --- |
| Empty schema | All 647 cases passed. The table definitions and row counts matched before and after the run. |
| Pilot load | Both the normal rollback and a deliberate duplicate key error (1062) left the tables empty. |
| Full load | 3,145,336 rows across 32 tables. All 80 validation queries returned zero violations. |
| Reservations | 30,124 fulfilled bookings linked to sessions. The other 10,000 bookings had no session links. |
| Analytical results | All 40 queries passed before and after adding the time index. All 80 TSV outputs matched the original SHA-256 values. |

## A case the old check missed

If one of ten canceled reservations had a session link, the group could pass the old check. Now [VG07-13](04_SQL/09_Queries/analytics/VG07-13.sql) must show zero links for every unfulfilled group and one per fulfilled request. The runner also compares the combined count with an independent query. [Regression tests](04_SQL/09_Queries/test_analytics.py)

## Restricted reporting

A temporary test user with only the analyst role reproduced error 1143 on the original inventory view. The [optional procedure](04_SQL/07_Security/070_analyst_regional_inventory.sql) returned all five regional totals, matching the trusted query. A direct read of the regions table still failed with error 1142. The original analyst account stayed locked.

The procedure is a separate way to read the totals. The original view still fails on this setup. Installing the procedure brings the routine count from 41 to 42 and leaves the 32 tables unchanged. We did not rerun the full set of 46 runtime assertions or the three-tier timing experiments.

[Restore sequence](docs/RESTORE.md) · [Original security results](04_SQL/10_Testing/PHASE_5_5_COMPLETION_REPORT.md) · [Reference hashes](04_SQL/09_Queries/evidence/analytics_results.json)
