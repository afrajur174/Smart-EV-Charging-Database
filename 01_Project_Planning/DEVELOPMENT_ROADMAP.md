# VoltGrid development milestones

| Stage | What we built | Where to check it |
| --- | --- | --- |
| 1–3. Scope and model | Defined the charging workflow and the relationships among customers, vehicles, ports and charges | [Specification](PROJECT_SPECIFICATION.md) · [Conceptual diagram](../docs/figures/fig_conceptual_er.png) |
| 4. Relational design | Separated history and evidence from current records | [Schema](../03_Database_Design/LOGICAL_DATABASE_SCHEMA.md) · [Normalization](../03_Database_Design/NORMALIZATION_ANALYSIS.md) |
| 5. Implementation | Added tables, guarded procedures, roles and history triggers | [SQL guide](../04_SQL/README.md) · [Constraint tests](../04_SQL/10_Testing/PHASE_5_3_TEST_REPORT.md) |
| 6. Data | Generated and validated linked synthetic records | [Dataset](../05_Data/README.md) |
| 7. Analytics | Wrote 40 queries with independent checks | [Query catalog](../04_SQL/09_Queries/ANALYTICAL_QUERY_CATALOG.md) |
| 8–9. Performance | Compared ten workloads across three sizes and measured index costs | [Results](../07_Performance_Results/PHASE_7_TO_9_REPORT.md) |
| Follow-up tests | Checked concurrent bookings, restricted reporting and the effect of wider date ranges | [Verification](../VERIFICATION.md) |
| Delivery | Built a single import file and restored it on a separate instance | [Import guide](../04_SQL/12_Export/README.md) |


[Current installation order](../docs/RESTORE.md) · [Original implementation review](../04_SQL/10_Testing/PHASE_5_7_COMPLETION_REPORT.md)

## Recommended Phase 5.4 implementation and testing plan

The [Phase 5.3 report](../04_SQL/10_Testing/PHASE_5_3_TEST_REPORT.md) proposed testing the write paths after checking the empty schema. The sequence was to verify the database identity, test receipt replay and rollback, and then run competing transactions in separate sessions. The [Phase 5.4 results](../04_SQL/10_Testing/PHASE_5_4_TEST_REPORT.md) record the original outcomes. The [current booking test](../04_SQL/10_Testing/run_runtime.py) also checks that both sessions are waiting before it releases the station lock.
