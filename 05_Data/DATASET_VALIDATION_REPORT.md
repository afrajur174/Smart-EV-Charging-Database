# VoltGrid Phase 6 dataset validation

**PASS, 2026-12-10 CST.** All 80 SQL checks returned zero violations on the pilot and full dataset. The full load also matched all 32 exact table counts, the five approved station and port distributions, the configured technician allocations and the reference minimums. A separate connection verified the retained counts after commit. [Native load evidence](generated/100k/load_commit.json) [Pilot evidence](generated/pilot/load_pilot.json) [Post-commit baseline](generated/100k/post_commit_baseline.json)

## Integrity coverage

| Area | Validation performed | Observed |
| --- | --- | --- |
| Foreign keys | Anti-joins for all 43 approved paths, including composite columns | 0 orphans |
| Missing and invalid values | NOT NULL, key and CHECK enforcement on INSERT, plus required evidence and exact-count checks | 0 rejected full-load rows or count mismatches |
| Ownership, reservations and compatibility | One current owner per EV, contiguous periods, valid booking and charging windows, matching fulfillment, walk-in duration and buffer, and model and connector matches | 0 violations |
| Operational overlap | No conflicting sessions, bookings or technician work, and no overlapping equipment, ownership or tariff histories | 0 violations |
| Faults and maintenance | Region, port and timestamp scope, active equipment, blocking intervals and no operating conflicts | 0 violations |
| Metering and settlement | Cadence, boundaries, segment-scoped power and monotonicity, unique event tokens, assessment evidence and anomaly snapshots | 0 violations |
| Tariffs, billing and payments | Applicable published tariff, accepted assessment, calculated charge, exact DECIMAL rounding, capture timing and uniqueness, and refund headroom | 0 violations |
| Audit | Matching synthetic operation receipts and ordered audit timestamps | 0 violations |

The load ran on MySQL 8.0.46 with FK and unique checks enabled and all ten UPDATE and DELETE guards installed. The raw evidence records all 80 named results. Explicitly modeled anomalies and failed attempts are expected source records. Validation checked their permitted states, evidence and financial treatment. Routine authorization and transaction interleavings have separate Phase 5 evidence. [Validation SQL](dataset_validation.py) [Functional and concurrency evidence](../04_SQL/10_Testing/PHASE_5_6_COMPLETION_REPORT.md)

## Exact retained counts and allocated storage

SQL and gzip columns measure the generated INSERT streams. InnoDB columns report approximate live allocated lengths. The clustered data length includes primary-index storage. [Archive manifest](generated/100k/manifest.json) [Live storage snapshot](generated/100k/storage_footprint.json)

| Base table | Rows | SQL bytes | Gzip bytes | InnoDB data bytes | InnoDB secondary-index bytes |
| --- | ---: | ---: | ---: | ---: | ---: |
| regions | 5 | 179 | 159 | 16,384 | 16,384 |
| operators | 1 | 125 | 124 | 16,384 | 16,384 |
| connector_types | 3 | 197 | 151 | 16,384 | 16,384 |
| users | 5,000 | 390,713 | 35,839 | 425,984 | 131,072 |
| vehicle_models | 30 | 1,347 | 400 | 16,384 | 16,384 |
| payment_methods | 3 | 210 | 164 | 16,384 | 16,384 |
| audit_logs | 901,565 | 155,490,603 | 21,040,517 | 142,262,272 | 0 |
| operation_requests | 901,565 | 129,092,976 | 46,028,146 | 115,261,440 | 0 |
| stations | 300 | 26,867 | 3,551 | 65,536 | 49,152 |
| vehicle_model_connectors | 45 | 554 | 268 | 16,384 | 16,384 |
| vehicles | 2,000 | 90,699 | 13,191 | 131,072 | 131,072 |
| tariffs | 3 | 190 | 148 | 16,384 | 32,768 |
| technicians | 100 | 4,814 | 838 | 16,384 | 32,768 |
| charging_ports | 1,000 | 49,013 | 7,577 | 98,304 | 65,536 |
| station_status_history | 450 | 35,816 | 2,455 | 65,536 | 0 |
| vehicle_ownerships | 2,200 | 97,028 | 13,837 | 131,072 | 163,840 |
| tariff_versions | 12 | 1,049 | 314 | 16,384 | 16,384 |
| port_status_history | 1,600 | 129,313 | 8,450 | 163,840 | 0 |
| reservations | 40,124 | 5,523,846 | 1,083,198 | 4,734,976 | 3,178,496 |
| fault_events | 4,541 | 608,571 | 85,005 | 524,288 | 245,760 |
| maintenance_tasks | 5,000 | 829,280 | 120,740 | 1,589,248 | 540,672 |
| fault_blocks | 4,541 | 281,425 | 49,342 | 294,912 | 0 |
| charging_sessions | 100,000 | 17,521,646 | 3,247,287 | 14,172,160 | 13,189,120 |
| meter_segments | 99,006 | 3,686,325 | 706,472 | 4,734,976 | 0 |
| session_energy_assessments | 99,011 | 9,995,349 | 1,872,649 | 9,977,856 | 0 |
| session_energy_records | 384,515 | 38,261,116 | 7,851,438 | 36,257,792 | 22,102,016 |
| session_charges | 95,106 | 6,044,077 | 1,635,589 | 7,880,704 | 2,637,824 |
| metering_anomalies | 3,919 | 403,489 | 46,550 | 442,368 | 114,688 |
| assessment_readings | 384,515 | 8,093,264 | 963,688 | 17,367,040 | 8,929,280 |
| payments | 102,839 | 11,247,999 | 2,554,954 | 16,384 | 49,152 |
| assessment_anomalies | 3,919 | 94,762 | 10,760 | 16,384 | 16,384 |
| refunds | 2,418 | 279,052 | 62,327 | 16,384 | 32,768 |
| **Total** | **3,145,336** | **388,281,894** | **87,446,128** | **356,777,984** | **51,757,056** |

Total approximate InnoDB allocation was 408,535,040 bytes (389.6 MiB). This estimate excludes server-wide overhead such as redo, undo and binary logs.

## Regional network and demand

| Fictional region | Stations | Ports | Technicians | Sessions | Share |
| --- | ---: | ---: | ---: | ---: | ---: |
| Shanghai | 80 | 268 | 27 | 28,678 | 28.68% |
| Beijing | 70 | 232 | 23 | 22,945 | 22.95% |
| Shenzhen | 60 | 200 | 20 | 20,550 | 20.55% |
| Nanjing | 50 | 167 | 17 | 15,025 | 15.03% |
| Hangzhou | 40 | 133 | 13 | 12,802 | 12.80% |

Simulated initiations peak during the 20:00 local hour with 21,956 starts. Hourly counts include canceled and failed initiations. Duration counts use sessions with a recorded start. [Synthetic assumptions](SYNTHETIC_ASSUMPTIONS.md)

| Local hour (CST) | Shanghai | Beijing | Shenzhen | Nanjing | Hangzhou | All |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 00:00 | 0 | 0 | 0 | 0 | 0 | 0 |
| 01:00 | 0 | 0 | 0 | 0 | 0 | 0 |
| 02:00 | 0 | 0 | 0 | 0 | 0 | 0 |
| 03:00 | 0 | 0 | 0 | 0 | 0 | 0 |
| 04:00 | 0 | 0 | 0 | 0 | 0 | 0 |
| 05:00 | 70 | 50 | 37 | 49 | 34 | 240 |
| 06:00 | 1,058 | 807 | 476 | 583 | 486 | 3,410 |
| 07:00 | 221 | 174 | 112 | 106 | 100 | 713 |
| 08:00 | 3,123 | 2,553 | 1,356 | 1,668 | 1,356 | 10,056 |
| 09:00 | 106 | 116 | 89 | 65 | 54 | 430 |
| 10:00 | 1,706 | 1,466 | 1,112 | 911 | 739 | 5,934 |
| 11:00 | 186 | 144 | 206 | 92 | 78 | 706 |
| 12:00 | 2,475 | 1,978 | 2,462 | 1,302 | 1,087 | 9,304 |
| 13:00 | 140 | 123 | 119 | 78 | 74 | 534 |
| 14:00 | 2,133 | 1,638 | 1,787 | 1,091 | 990 | 7,639 |
| 15:00 | 200 | 173 | 175 | 98 | 86 | 732 |
| 16:00 | 2,774 | 2,261 | 2,464 | 1,478 | 1,255 | 10,232 |
| 17:00 | 396 | 297 | 239 | 189 | 174 | 1,295 |
| 18:00 | 5,430 | 4,287 | 3,267 | 2,810 | 2,430 | 18,224 |
| 19:00 | 426 | 375 | 287 | 258 | 224 | 1,570 |
| 20:00 | 6,445 | 5,065 | 4,385 | 3,269 | 2,792 | 21,956 |
| 21:00 | 106 | 97 | 145 | 53 | 61 | 462 |
| 22:00 | 1,683 | 1,341 | 1,832 | 925 | 782 | 6,563 |
| 23:00 | 0 | 0 | 0 | 0 | 0 | 0 |

## Operational outcomes

| Area | Outcome | Rows | Amount (CNY) |
| --- | --- | ---: | ---: |
| User eligibility | active | 4,852 | n/a |
| User eligibility | deactivated | 148 | n/a |
| Session | canceled | 970 | n/a |
| Session | completed | 95,153 | n/a |
| Session | failed | 1,002 | n/a |
| Session | interrupted | 2,875 | n/a |
| Charging duration in minutes | 30 to 44 | 39,208 | n/a |
| Charging duration in minutes | 45 to 60 | 49,419 | n/a |
| Charging duration in minutes | Under 30 | 9,401 | n/a |
| Reservation | canceled | 3,333 | n/a |
| Reservation | expired | 3,334 | n/a |
| Reservation | fulfilled | 30,124 | n/a |
| Reservation | rejected | 3,333 | n/a |
| Assessment revision | accepted | 96,077 | n/a |
| Assessment revision | under review | 2,934 | n/a |
| Payment attempt | failed | 10,882 | 222,130.07 |
| Payment attempt | reconciliation required | 2,288 | 46,812.25 |
| Payment attempt | succeeded | 89,669 | 1,826,849.36 |
| Refund attempt | failed | 219 | 2,058.06 |
| Refund attempt | succeeded | 2,199 | 21,529.22 |
| Meter anomaly | duplicate conflict / reconciled | 985 | n/a |
| Meter anomaly | late reading / reconciled | 983 | n/a |
| Meter anomaly | missing interior / open | 973 | n/a |
| Meter anomaly | reset / open | 978 | n/a |
| Fault | blocking | 1,666 | n/a |
| Fault | critical | 2,875 | n/a |
| Maintenance task | corrective / completed | 1,666 | n/a |
| Maintenance task | preventive / canceled | 115 | n/a |
| Maintenance task | preventive / completed | 3,219 | n/a |

Issued charges cover 1,807,464.258 kWh and total CNY 1,937,231.42. Successful captures total CNY 1,826,849.36, with CNY 21,529.22 refunded. Net successful cash is CNY 1,805,320.14. Amounts on failed or unresolved attempts are requested amounts. Assessment counts represent revisions.
