# Development roadmap

| Phase | Planned work | Exit evidence |
| --- | --- | --- |
| 1. Initialization | Create the workspace structure, specification, roadmap, status, environment notes and decision log | Requested files and folders verified |
| 2. Requirements and research | Review the course template, verify sources, refine business rules and confirm scope | Approved scope and traceable sources |
| 3. Conceptual architecture | Define entities, relationships and lifecycle rules | Reviewed ER model |
| 3.1. Conceptual finalization | Resolve the independent review findings and incorporate authorized policies | Corrected concepts, verified document consistency and recorded residual decisions |
| 4. Logical database design and normalization | Derive relations, candidate keys, functional dependencies and integrity rules | Reviewed logical model and normalization analysis |
| 5.1. MySQL verification and SQL preparation | Inspect installed tools, prepare schema and read-only verification SQL, and perform static checks | Reviewable scripts, environment evidence and recorded live preflight status |
| 5.2. MySQL deployment | Completed on 2026-12-09 CST after schema definition and event inventory verification. | All deployment acceptance criteria passed. |
| 5.3. Database constraint and integrity testing | Completed on 2026-12-09 CST. | 647 passing tests with named CHECK violations, key and FK behavior, exact decimal parity and verified rollback cleanup. [Test report](../04_SQL/10_Testing/PHASE_5_3_TEST_REPORT.md) |
| 5.4. Guarded operational write paths | Completed on 2026-12-09 CST. | 22 verified routines, all 13 contracts, 187 operational assertions and 647 passing regression cases. [Test report](../04_SQL/10_Testing/PHASE_5_4_TEST_REPORT.md) |
| 5.5. Triggers, security, access control and audit protection | Completed on 2026-12-09 CST with all ten guards installed. The restricted suite passed 45 of 46, and the owner accepted deferred analyst reporting. | Nine new DELETE probes, 59 UPDATE-stage probes, 36 replacement INSERT checks and the 53-object match. [Completion report](../04_SQL/10_Testing/PHASE_5_5_COMPLETION_REPORT.md) |
| 5.6. Functional and concurrency testing | Completed on 2026-12-09 CST using the existing instance and preserved operational evidence. | Six final-schema tests for lock waits, rollback, receipt handling and session reconciliation. Prior 187 workflow assertions and seven races retained. [Completion report](../04_SQL/10_Testing/PHASE_5_6_COMPLETION_REPORT.md) |
| 5.7. Final implementation review | Completed on 2026-12-10 CST. Matched the deployed definitions and empty baseline and prepared ordered logical restore bundles. | 53 programmable objects, unchanged table definitions, final manifest and verified university template. [Completion report](../04_SQL/10_Testing/PHASE_5_7_COMPLETION_REPORT.md) |
| 6. Synthetic dataset generation | Completed on 2026-12-10 CST. Validated a pilot, rehearsed failure recovery and committed 100,000 sessions with the 77 integrity indexes intact. | 3,145,336 verified rows, 80 passing checks and reproducible 10k, 50k and 100k archives. [Completion report](../05_Data/PHASE_6_COMPLETION_REPORT.md) |
| 7. Advanced SQL and analytics | Completed on 2026-12-10 CST using the approved live reference data. | 40 validated queries and full native output across eight categories. [Completion report](../04_SQL/09_Queries/PHASE_7_COMPLETION_REPORT.md) |
| 8. Baseline performance experiments | Completed on 2026-12-10 CST across physical 10k, 50k and 100k tiers. | 900 measured executions, matched workload results, 60 plans and scalability analysis. [Baseline report](../07_Performance_Results/PHASE_8_BASELINE_REPORT.md) |
| 9. Performance optimization | Completed on 2026-12-10 CST. Retained one optional index and an equivalent maintenance query rewrite. | 36 paired read comparisons, 21 allocation estimates, write probe, and 78 verified reference indexes. [Optimization report](../07_Performance_Results/PHASE_9_OPTIMIZATION_REPORT.md) |
| 10. Academic report | Completed on 2026-12-11 CST. Verified the template, numerical claims, three required screenshots and final render. | Matching 26-page Word and PDF, checked references and figures, evidence matrix, and staged database companion. [Completion report](../08_Report/PHASE_10_COMPLETION_REPORT.md) |
| 11. Final hand-in preparation | Automated preparation complete on 2026-12-11 CST. The empty-schema restoration passed, and the report and package were refreshed. Group details, any approved GitHub actions and actual hand-in remain. | Checked Word, PDF, electronic database and package checksums, with administrator and independent developer restoration evidence. [Phase 11 status](../09_Final_Submission/PHASE_11_STATUS_REPORT.md) |

## Development workflow

Work autonomously inside the approved phase and schema on routine implementation, SQL execution, repairs, tests and documentation. Use separate owner approval for material scope or architecture changes, destructive operations affecting valuable data, administrative privilege changes, global server or operating-system settings, additional instances and the start of a major phase.

Use the dedicated CLI for developer work and consolidate actions that genuinely require an administrator. The live schema now holds the preserved reference dataset. Use the tier archives and the documented restore procedure when a separately authorized empty target is available.

Record approved business rules, maintain phase baselines, and preserve non-sensitive commands, test outcomes and fixture cleanup. Retain generator seeds, workload parameters, plans and raw results. Describe the security controls and experiment limitations accurately in the report.

## Phase 5.4 implementation and testing baseline

1. Use the Phase 5.3 integrity baseline and confirm the dedicated CLI identity, UTC session setup and FK checks. Use the approved transaction contracts to map each guard and test to its requirement. [Transaction design](../03_Database_Design/TRANSACTION_DESIGN.md) · [Requirements traceability](../03_Database_Design/REQUIREMENTS_TRACEABILITY.md)
2. Implement request receipts, scope checks, audit records, lock ordering and rollback handling first. Then deliver dependency-ordered batches for ownership and tariff publication, reservation and charging lifecycle, metering and settlement, payments and refunds, and fault, maintenance and return-to-service handling. Validate each batch through the same write path intended for normal operation.
3. Use a small deterministic fixture set within the authorized VoltGrid scope. Cover successful and rejected writes, cutoff boundaries including microseconds, UTC timestamps, DECIMAL rounding, rollback after a partial failure, repeated request keys and mismatched payloads. Check after each fixture run for unintended schema or data changes.
4. Use two dedicated CLI sessions with controlled interleavings for competing reservations and charging starts, tariff activation, faults and maintenance, settlement cutoff, duplicate capture and refunds near the available limit. Check outcome counts, lock timeout and deadlock handling, and consistent receipt replay after recovery.
5. Retain statements, exit codes, expected versus actual outcomes and runnable test instructions for each batch. Re-run the approved integrity and schema checks and trace any authorized schema additions to the approved scope before recommending operational acceptance.
