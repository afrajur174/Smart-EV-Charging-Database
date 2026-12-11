# Functional requirements traceability

All 12 Phase 2 functional requirements have conceptual coverage. This matrix preserves existing FR and BR identifiers. Phase 3.1 adds planned validation for the approved policies. Tests are planned for later authorized phases. See the functional requirements (project records) and business rules (project records).

| FR | Subsystems | Primary conceptual entities | Relationships | Business rules | Planned validation |
| --- | --- | --- | --- | --- | --- |
| FR-001 | Charging Infrastructure, Historical Records and Auditing | regions, operators, stations, charging_ports, connector_types, station_status_history, port_status_history | R01–R04, R18–R19 | BR-001, BR-010 | VT-01. Register a port, reject missing parent, duplicate local identity and nonpositive power. Retrieve station and port state at an earlier date. |
| FR-002 | Customer and Vehicle Management, Historical Records and Auditing | users, vehicle_ownerships, audit_logs | R05, R10, R12–R13 | BR-002, BR-010 | VT-02. Keep a customer with zero vehicles, allow several vehicles for an eligible customer, reject charging for an ineligible customer, retain earlier references after deactivation, and verify stable audit identity on eligibility changes. |
| FR-003 | Customer and Vehicle Management | vehicles, vehicle_models, vehicle_model_connectors, vehicle_ownerships | R05–R08, R10, R12–R13 | BR-002 | VT-03. Reject simultaneous ownership, allow successive assignments at matching interval boundaries, reject transfer against active charging or a binding confirmed reservation, and retain historical owner attribution. |
| FR-004 | Charging Operations, Charging Infrastructure | charging_sessions, charging_ports, vehicle_ownerships, reservations, tariff_versions, fault_events, audit_logs | R11, R13–R14, R17, R18–R23, R34 | BR-003, BR-005, BR-008, BR-009 | VT-04. Race two starts on one port and two ports for one EV. Permit at most one applicable start. Reject unavailable ports, incompatible connectors and terminal-state restarts. Test stop at the authorized end and verify rejected starts create audit evidence without an invalid session. Rollback frees provisional claims. |
| FR-005 | Charging Operations | session_energy_records, session_energy_assessments, metering_anomalies, charging_sessions | R26–R27, R29, R35 | BR-004 | VT-05. Verify trusted cumulative deltas by meter segment. Replay an identical event, submit a conflicting replay, simulate a reset, omit boundaries and interior readings, and verify assessment versioning and the 24-hour manual reconciliation cutoff. |
| FR-006 | Reservations, Charging Operations | reservations, charging_ports, vehicle_ownerships, charging_sessions | R09, R11–R14 | BR-005 | VT-06. Race overlapping confirmations in authoritative order, allow adjacent slots, test durations 29/30/120/121 minutes, start at and beyond seven days, reject early start, and race grace cutoff with start. Verify unused-slot release, walk-in cap and buffer, planned maintenance and no reuse after interruption. |
| FR-007 | Billing and Payments, Charging Operations | tariffs, tariff_versions, charging_sessions, session_energy_assessments, session_charges | R15–R17, R28, R32, R35–R36 | BR-006, BR-010 | VT-07. Cross a tariff boundary, race publication against start, and advance one charging session past a rate change. Require one version binding, an accepted assessment of the same session, exact-decimal half-up parity, and an unchanged bill after late evidence. Include an interrupted billable session. |
| FR-008 | Billing and Payments, Network Analytics | session_charges, payments, payment_methods, refunds | R25, R30–R32 | BR-007, BR-010 | VT-08. Retry a definitive failure, reconcile uncertainty at 30 minutes, replay a request, and race refunds. Verify single capture, refund headroom, and no automatic reopening after refund. |
| FR-009 | Fault and Maintenance Management, Charging Infrastructure | fault_events, charging_sessions, stations, charging_ports, port_status_history, station_status_history | R18–R21, R34 | BR-001, BR-008 | VT-09. Record two overlapping blocking faults on one port. Resolve them independently and verify availability is restored only after all applicable blocks end. Reject missing and dual targets, verify immediate critical interruption and causal scope, and confirm that earlier occurrence does not retroactively block service. |
| FR-010 | Fault and Maintenance Management | maintenance_tasks, technicians, regions, fault_events, stations, charging_ports | R22–R24, R33, R37 | BR-009, BR-010 | VT-10. Complete preventive work without a fault and corrective work with a matching fault. Require home region, reject overlapping active assignments and invalid timing, and verify planned booking blocks and active charging blocks. |
| FR-011 | Network Analytics, Charging Operations, Billing and Payments | regions, stations, charging_ports, charging_sessions, reservations, status histories, session_energy_assessments, session_charges, payments, refunds, fault_events, maintenance_tasks | R01, R03, R09, R11, R14, R18–R23, R29–R32, R35–R36 | BR-003–BR-010 | VT-11. Independently reconcile volume, energy, utilization, outage duration, bookings, billed and collected amounts, refunds and maintenance. Test CST midnight boundaries independently for session completion, capture and refund completion. Prevent double counting when joining child records or overlapping outages. |
| FR-012 | Historical Records and Auditing, Charging Infrastructure, Customer and Vehicle Management, Billing and Payments | vehicle_ownerships, status histories, tariff_versions, session_energy_assessments, session_charges, payments, refunds, audit_logs | R05, R10, R12–R13, R17–R19, R28, R30–R32, R35–R36 | BR-002, BR-006–BR-010 | VT-12. Retire a port, change ownership, publish a new tariff and issue a refund. Prior owners, rate, assessment, bill, outcome and provenance remain queryable. Test audit validation and actor attribution after retirement. |

## Gaps and dependencies

All 12 FRs have conceptual coverage. Implementation evidence remains pending. Open policy parameters are tracked by DR identifier in the decision review (project records). Customer reviews and chargebacks are excluded from the initial scope.

This phase contributes conceptual integrity and history controls to NFR-001, NFR-003 and NFR-004. Formal dependency analysis and normalization (NFR-002) begin in Phase 4 upon approval. Performance, scalability and reproducibility (NFR-005–008) require the later logical, implementation and experimental artifacts and evidence.

## Phase 4 logical overlay

The earlier matrix is the preserved conceptual mapping. This overlay identifies logical enforcement, including all eight NFRs. Validation cases are specifications for later authorized work.

| Requirement | Logical enforcement path | Planned evidence |
| --- | --- | --- |
| FR-001 | regions, operators, stations, charging_ports, connector types and status histories. LC-01–04. | VT-01 key, reference, range and as-of tests. |
| FR-002 | users, ownerships, audit_logs, operation_requests. LC-05 and TX-02. | VT-02 deactivation, cancellation, rejected activity and safe completion. |
| FR-003 | vehicles, vehicle_models, connector bridge, vehicle_ownerships. LC-05/07, TX-05. | VT-03 transfer racing a booking or charging and change history. |
| FR-004 | reservations, charging_sessions, receipt, fault and compatibility paths. LC-07/13, TX-03/04/11. | VT-04 exclusive startup and charging, two-minute timeout, no restart. |
| FR-005 | session_energy_records, meter_segments, anomalies, assessments and both exact evidence bridges. LC-09/10, TX-07. | VT-05 duplicate, reset, timeout, plausible power and review cases. |
| FR-006 | reservation, port, ownership, planning block and booking-to-session paths. LC-06/07, TX-01/02/03/12. | VT-06 overlap by vehicle across ports, grace and walk-in boundaries. |
| FR-007 | tariffs, tariff_versions, assessment and immutable charge provenance. LC-08/10, TX-06/07/08. | VT-07 effective cutover, zero rate, exact amount and late reading. |
| FR-008 | session_charges, payments, refunds, payment_methods, receipt. LC-11/12/16, TX-09/10. | VT-08 uncertain capture, one attempt success, zero value and concurrent refunds. |
| FR-009 | fault_events, fault_blocks, status histories, primary fault link. LC-13, TX-11/13. | VT-09 fault timing, causality, union of blockers and clearance. |
| FR-010 | technicians, regions, maintenance_tasks, fault target. LC-14, TX-12/13. | VT-10 simultaneous technician work, booking versus maintenance plan. |
| FR-011 | Logical reporting measures and existing operational and financial paths. LC-17. | VT-11 CST day, insufficient evidence, calendar and operable time, refund attribution. |
| FR-012 | Effective histories, accepted evidence, immutable financial records and audit/receipts. LC-15/16. | VT-12 replay, append-only correction, attribution and retirement. |
| NFR-001 | Domain and key rules LC-01–17, with FKs and guarded writes. | Rejection fixtures, terminal state checks and chronology reconciliation. |
| NFR-002 | Candidate and FD catalogs, per-relation normalization and two documented exceptions. | Dependency review and snapshot parity. |
| NFR-003 | Trusted mutation role, administrative approval and minimal audit payload. | Grant tests and secret-free package review. |
| NFR-004 | Global guards, receipt, rollback and financial serialization. | W07 interleavings with forced timeout, deadlock and retry. |
| NFR-005 | Mandatory integrity inventory and candidate indexes. | B0/B1/B2 query plans, elapsed time, rows examined, writes and storage. |
| NFR-006 | Core 10k/50k/100k tiers, optional 1M. | Matched results and tier cardinalities. |
| NFR-007 | Acyclic dependency order, exact domains and documented write phases. | Later clean authorized setup and integrity validation. |
| NFR-008 | Deterministic generator plan, context, parameters and raw evidence. | Re-run equivalent loads and selected benchmark cases with recorded manifests. |

Constraints (project records) · [Transactions](TRANSACTION_DESIGN.md) · Logical review (project records)

## Phase 5.1 implementation coverage

| Requirements | Prepared physical controls | Remaining evidence |
| --- | --- | --- |
| FR-001–003, FR-012 | Infrastructure, account, ownership and history keys and row-domain checks. | Temporal ownership, deactivation, audit privileges and immutable history require trusted paths. |
| FR-004–006 | Port and ownership references, nullable fulfillment uniqueness, booking window and lifecycle predicates, raw evidence and accepted-assessment keys. | Booking concurrency, startup and restart, exact metering validation and expiry remain runtime work. |
| FR-007–008 | Tariff, accepted assessment, immutable bill structure, DECIMAL amount check, payment/refund tokens and row ranges. | Approved ±60-second and power metering rules, tariff binding, issued charge protection, reconciliation and refund headroom require trusted runtime enforcement. |
| FR-009–011 | Fault/maintenance targets, XOR, state/time checks, and source facts supporting CST measures. | Fault attribution, time overlap unions, operator clearance and reporting queries need later phases. |
| NFR-001–008 | Static catalog reconciliation, exact domains, deterministic ordering and read-only metadata verifiers. | Deployment behavior, write-path privilege and concurrency, generator reproducibility and benchmark results remain pending. |

Phase 5.1 static evidence and runtime limits are in the compatibility review (project records).

## Phase 5.2 runtime evidence

The owner reported successful manual deployment of all nine layers. Direct CLI verification matched the approved tables, columns, keys, FK actions, indexes, engines, collations and all 176 enforced CHECK predicates supporting FR-001–012 and NFR-001. No unexpected views, routines, triggers or generated columns were found. The authorized Workbench result confirms zero scheduled events. Phase 5.2 definition verification is complete. Event inventory screenshot (project records) Application behavior, negative constraint tests, UTC write behavior, concurrency and benchmarks remain in their later phases. Phase 5.2 final review (project records)

## Phase 5.3 runtime evidence

All 647 cases passed. The case catalog (project records) maps each test to its requirement. Its test IDs join directly to the actual outcomes (project records) and constraint coverage (project records).

| Requirements | Observed in Phase 5.3 | Remaining validation |
| --- | --- | --- |
| FR-001–003, FR-012 | Infrastructure, account, ownership, history and audit fixture keys, references, required values and row-domain checks passed. | Temporal ownership, deactivation, append-only history and audit authorization. |
| FR-004–006 | Session and booking references, timing, nullable fulfillment uniqueness, meter evidence and assessment keys passed. | Concurrent booking and start, lifecycle transitions, segment continuity, metering tolerance and review, plus cutoff behavior. |
| FR-007–008 | Exact rounding parity, tariff and charge checks, and payment and refund key, amount and state checks passed. | Effective tariff selection, immutable issued charges, capture exclusivity, reconciliation and refund headroom. |
| FR-009–010 | Fault and maintenance target XOR, valid targets, FK restrictions and timing and state checks passed. | Scope, blocking, maintenance overlap and clearance workflow. |
| FR-011 | Validated the declarative domains and references of analytic source tables. | Verify reporting queries, CST attribution and reconciliation. |
| NFR-001, NFR-004 | All declared row-level violations were rejected as expected. The suite demonstrated explicit rollback, rollback to savepoint and disconnect cleanup after an error. | Guarded-path failure and recovery, authorization, idempotency and concurrency. |
| NFR-007–008 | The deterministic suite and complete execution evidence are reproducible on the deployed empty baseline. | Reproducible operational load, result validation and benchmark artifacts in later phases. |

Phase 5.3 measured declarative and basic transaction behavior. The results leave the planned guarded operations and performance requirements open. [Phase 5.3 report](../04_SQL/10_Testing/PHASE_5_3_TEST_REPORT.md)

## Phase 5.4 guarded operations

The deployed procedures cover all 13 transaction contracts. The 16 operational scenarios passed 187 assertions, including the targeted race cases. All 647 declarative regressions passed with the approved routine inventory. Contract coverage (project records) · [Phase 5.4 report](../04_SQL/10_Testing/PHASE_5_4_TEST_REPORT.md)

| Requirements | Phase 5.4 evidence | Remaining evidence |
| --- | --- | --- |
| FR-001–003 | Guarded operational port and customer checks, ownership succession, eligibility and cancellation | Complete infrastructure administration and least-privilege caller paths |
| FR-004–006 | Reservation and charging lifecycle, compatibility, scoped meter ingestion, evidence and cutoff review | Broader interleavings and long-running service orchestration |
| FR-007–008 | Historical tariff binding, exact issuance, simulated capture and reconciliation, refund headroom | Later integration and comprehensive concurrent financial scenarios |
| FR-009–010 | Prospective blocks, critical interruption, overlapping causes, technician assignment, planning and verified completion/clearance | Comprehensive multi-operation and authorization coverage |
| FR-011 | Operational source records available through verified write paths | Analytics queries, CST attribution and reconciliation |
| FR-012 | Typed audit events, durable receipts, evidence revisions and preserved issued operands | Runtime grant enforcement and immutable-history access tests |
| NFR-001, NFR-004 | Approval guards, receipt replay, known-error rollback, committed outcome checks and full declarative regression | Phase 5.6 comprehensive concurrency and recovery |
| NFR-003, NFR-007, NFR-008 | Invoker boundary documented, native reproducible setup and test evidence, verified fixture cleanup | Least-privilege roles, authorized dataset and benchmark reproducibility |

## Phase 5.5 security acceptance

| Requirements | Deployed controls | Actual acceptance state |
| --- | --- | --- |
| FR-002/003/006, NFR-003 | Direct runtime identity binding, customer-owned reservation access and protected helper entry points | Seven TLS identities were verified. The runtime suite passed 45 assertions, including cross-customer denial and protected entry-point tests. |
| FR-004/005/007–010 | Distinct operator, administrator, technician and finance wrappers, plus immutable raw readings and charges | Operational regression passed 187 assertions. All ten history guards and 68 targeted probes were verified across the UPDATE and DELETE stages. |
| FR-011/012, NFR-003 | Role-scoped audit view and protected audit, tariff and receipt rows | Restricted auditor reporting passed. The owner accepted the deferred analyst read, and the trusted developer inventory query is available. |
| NFR-001/004/007 | Staged fixtures, immutable history triggers, regression gates, before-and-after definition verification | All 647 original declarative tests and 36 replacement INSERT checks passed. The 53-object inventory matched and all 32 tables were empty. |

The independent Phase 5.5 review links FR-002/004/005/010 and NFR-001/003/004 to ownership and assignment checks, the verified clock correction and gateway session guards. It maps FR-007/012 and NFR-001/007 to the 45 historical mutation cases and their revised trigger, INSERT or pre-trigger evidence. Six findings (project records) Case reconciliation (project records)

Threat model (project records) [Phase 5.5 completion report](../04_SQL/10_Testing/PHASE_5_5_COMPLETION_REPORT.md)

The clock correction verified FR-002/004/005/008/009/010/012 and NFR-001/003/004 through 29 targeted assertions. The probes cover audited deactivation, expiry and startup decisions, metering and payment cutoffs, fault and maintenance timestamps, UTC rejection, and receipt replay. Clock evidence (project records)

## Phase 5.6 functional and concurrency acceptance

Phase 5.6 retained the 187 workflow assertions and seven committed race probes across TX-01–13. Six new final-schema probes add station contention and rollback evidence for FR-003/004/006, payment and receipt serialization for FR-008/012, and complete session reconciliation for FR-003–008. All test fixtures were cleaned up and all 53 objects matched after the run. The report ties successful older workflows, including faults and maintenance, to the new evidence and records the isolation boundaries. [Phase 5.6 completion report](../04_SQL/10_Testing/PHASE_5_6_COMPLETION_REPORT.md)

## Phase 5.7 and Phase 6 evidence

The final live definition review preserved all safeguards and the Phase 5.6 transaction acceptance. Phase 6 supplied a reproducible workload for FR-001–012. Validation covered regional equipment, ownership, reservation fulfillment, connector and tariff compatibility, charging and metering, ledger reconciliation, service history and synthetic audit correlation. The 43 FK anti-joins and 37 business checks passed on the pilot and 100k tiers. The rollback rehearsal and source hashes support the recovery and reproducibility evidence. Runtime behavior still refers to the Phase 5 suites, and formal performance requirements await authorized workloads. [Implementation review](../04_SQL/10_Testing/PHASE_5_7_COMPLETION_REPORT.md) [Dataset validation](../05_Data/DATASET_VALIDATION_REPORT.md)

## Phase 7 through 9 evidence

The 40 developer queries supply analytical evidence across FR-001–012. For NFR-005, physical baselines and paired results, plans, storage estimates, the write probe and the final index inventory are preserved. For NFR-006, all three checksum-verified archives were measured as physical datasets. The restricted analyst limitation and untested fresh full restore remain recorded. [Analytics catalog](../04_SQL/09_Queries/ANALYTICAL_QUERY_CATALOG.md) [Performance evidence](../07_Performance_Results/PHASE_7_TO_9_REPORT.md)
