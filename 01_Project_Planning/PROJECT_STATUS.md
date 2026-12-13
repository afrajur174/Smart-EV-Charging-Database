# VoltGrid verification status

[Our team](../CONTRIBUTORS.md) maintains one implementation on `main`. The first [pull request](https://github.com/afrajur174/Smart-EV-Charging-Database/pull/1) was merged. The later changes include the receipt locking fix and a second customer login for testing.

## What we verified on MySQL 8.0.44

| Area | Result |
| --- | --- |
| Schema | 32 tables, 43 foreign keys, 176 enforced checks and 647 passing constraint tests |
| Access | Eight TLS logins tested. The analyst read all five regional totals and could not read the regions table. |
| Concurrent bookings | 25 simultaneous pairs, including 20 races for one slot |
| Data | 3,145,336 rows and zero violations in 80 validation queries |
| Analytics | All 40 results matched before and after the time index |
| Standalone import | Restored on a separate instance with 41 procedures, ten triggers, two views and 78 indexes. All 40 results matched again. |

[How to repeat the checks](../VERIFICATION.md) · [Build the SQL file](../04_SQL/12_Export/README.md)

## Reading the earlier results

The [original security run](../04_SQL/10_Testing/PHASE_5_5_COMPLETION_REPORT.md) recorded 45 of 46 checks. A later test reproduced the analyst view error and verified the fix. The new tests exercise a different set of cases. The [original performance results](../07_Performance_Results/PHASE_9_OPTIMIZATION_REPORT.md) and the [date-range experiment](../04_SQL/11_Performance/README.md) also belong to separate runs.
