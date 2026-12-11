# VoltGrid Phase 6 synthetic dataset completion

**Complete, 2026-12-10 CST.** The reference dataset committed on the existing MySQL 8.0.46 VoltGrid instance. Verification finished at 01:46:40 CST. It holds **3,145,336 rows across 32 tables**, including **100,000 charging sessions**, **384,515 meter readings** and **5,000 maintenance tasks**. [Validation report](DATASET_VALIDATION_REPORT.md) Full load evidence (project records)

| Reference target | Observed |
| --- | ---: |
| Fictional operating regions | 5 |
| Charging stations | 300 |
| Charging ports | 1,000 |
| Registered users | 5,000 |
| Electric vehicles | 2,000 |
| Technicians | 100 |
| Maintenance tasks, minimum 5,000 | 5,000 |
| Charging sessions, minimum 100,000 | 100,000 |
| Meter readings, minimum 200,000 | 384,515 |

All five regional station and port quotas match. Every table is populated. The 32-table baseline, 41 procedures, 10 triggers, two views, 199 columns, 43 foreign keys, 176 enforced CHECK constraints and 77 integrity indexes remain in place. The original university report template still matches its recorded SHA-256. [Phase 5.7 implementation review](../04_SQL/10_Testing/PHASE_5_7_COMPLETION_REPORT.md) Post-commit baseline (project records)

## Pilot, recovery and committed load

- The 600-session pilot staged 33,841 rows. It passed 80 SQL checks and rolled back explicitly. A separate connection verified zero rows in every table. A second generation produced identical compressed payload hashes. Pilot validation (project records) Archive comparison (project records)
- The recovery rehearsal staged the same pilot before provoking duplicate-key error 1062. The MySQL client exited with status 1. Disconnect rolled back the transaction, and a separate connection again verified all 32 empty tables. Expected failure and recovery (project records)
- The full load used one InnoDB transaction. A separate client still saw the empty baseline after staging. Insertion took 69.962 s, validation took 62.887 s and commit acknowledgment took 1.661 s. End-to-end elapsed time was 139.658 s, including connection, verification, archive checks and orchestration. All 80 SQL checks returned zero violations, and exact row counts matched after commit. Full execution (project records)

## Reproducible dataset tiers

The generator used seed 570610, Python 3.15.2 and a fixed synthetic 2025 schedule. Each archive manifest records the ordered 32-table load, input configuration, exact rows, sizes and hashes. The 10k session stream is a prefix of the 50k stream, which is a prefix of the 100k stream. Other table counts reflect the support records generated for each tier. [Generation and restore instructions](README.md) Tier verification (project records)

| Tier | Sessions | Meter readings | Total rows | Uncompressed SQL bytes | Gzip bytes | Generation (s) | Live status |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| pilot (project records) | 600 | 2,298 | 33,841 | 3,465,214 | 688,296 | 0.864 | Validated and rolled back |
| 10k (project records) | 10,000 | 38,394 | 359,196 | 44,187,893 | 9,868,039 | 4.988 | Generated and verified offline |
| 50k (project records) | 50,000 | 192,006 | 1,596,597 | 196,994,334 | 44,318,752 | 20.376 | Generated and verified offline |
| 100k (project records) | 100,000 | 384,515 | 3,145,336 | 388,281,894 | 87,446,128 | 39.160 | Committed and verified |

Live InnoDB table and index allocation was approximately 408,535,040 bytes (389.6 MiB). Generation and ingestion measurements describe this run. Workload benchmarking and optional index experiments remain pending Phase 7 authorization. Storage snapshot (project records)

## Scope and limitations

- The location names and workload profiles are simulated. A single modeled operator, fixed scheduling windows and selected anomaly and service histories represent a controlled research dataset. [Synthetic assumptions](SYNTHETIC_ASSUMPTIONS.md)
- The trusted loader wrote historical rows directly. Billing and receipt evidence was validated in the database. Routine calls, runtime authorization and contention are covered by the preserved implementation and functional test evidence. Restricted analyst reporting remains deferred at 45 of 46 runtime assertions passed. [Implementation review](../04_SQL/10_Testing/PHASE_5_7_COMPLETION_REPORT.md)
- The smaller tiers were prepared as reproducible payloads. The loaded 100k tier is the starting point for future read-only analysis. Comparing independently restored tiers requires an authorized empty target. Fresh definition restoration is documented and was reviewed offline. Restore guide (project records)
