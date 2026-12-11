# VoltGrid Phase 5.4 test report

**Completed on 2026-12-09 CST.** The dedicated MySQL CLI deployed 22 stored procedures, including 13 operation routines and nine internal helpers. The suite exercised all 13 approved transaction contracts. All 187 assertions across 16 operational scenarios passed. The final Phase 5.3 regression ran all 647 existing cases. The original table definitions and empty baseline were preserved. Phase 5.5 is ready for explicit scope and approval. Operational summary (project records) · Regression summary (project records)

## Execution environment and deployment

The native client connected over TCP at `127.0.0.1:3306` to MySQL 8.0.46, authenticated as `voltgrid_dev@localhost` with login path `voltgrid` and selected the `voltgrid` database. The initial settings were foreign-key checks enabled, strict SQL mode, REPEATABLE-READ and session time zone SYSTEM. Test sessions selected `+00:00`. Public operations require an idle autocommit session and set READ COMMITTED for their own transaction. The account had CREATE ROUTINE, EXECUTE, ALTER ROUTINE and required schema-local DML. The Windows PowerShell execution policy was Restricted. The native CLI was invoked from Python 3.15.2 without changes to host policy or server configuration. Initial session (project records) · Preflight grants (project records)

All 22 live signatures and bodies matched their final SQL sources. All routines use SQL SECURITY INVOKER with the recorded definer `voltgrid_dev@localhost`. Deployment and the two scoped routine-only corrections retained full native diagnostics and definitions. Live definition comparison (project records) · Procedure catalog (project records) · Deployment manifest (project records)

## Contracts and functional behavior

| Contracts | Observed behavior |
| --- | --- |
| TX-01 and TX-02 | Confirmed a guarded reservation, denied conflicts at the same port and across ports for a single EV, allowed adjacent windows, canceled on customer request, expired an unused booking at the cutoff and attributed future cancellations after deactivation. |
| TX-03 and TX-04 | Ran reserved and walk-in initiation, actual start and tariff binding, timeout and startup failure, completion and interruption. The suite checked connector compatibility, early-start rejection, buffer, actual fulfillment and no restart. |
| TX-05 and TX-06 | Closed and opened exclusive ownership intervals at the same instant, denied transfer during active charging or a binding booking, and published a zero-rate successor without rewriting the prior rate. |
| TX-07 and TX-08 | Ingested meter evidence, detected replay, duplicate conflict and a power review flag, checked boundary and cadence tolerance, and froze review and exact charge operands. Late processing required the manual path. A halfway amount based on 1.005 kWh at 1.0000 CNY/kWh was issued as 1.01 CNY. |
| TX-09 and TX-10 | Serialized capture and refund decisions. The suite denied split, zero and duplicate captures, observed uncertainty handling at the 30-minute threshold and limited pending plus successful refunds to the original amount. |
| TX-11, TX-12 and TX-13 | Verified critical interruption, prospective fault blocking, independent administrative clearance, planned-work conflicts and technician availability. Linked corrective work had to finish before its fault could clear. Verified completion of standalone preventive work ended its maintenance block, as approved by the owner. |

FR-001–010 and FR-012 have operational evidence through the covered paths. FR-011 reporting and analytics remain for later work. Contract and business-rule coverage (project records) · Per-case catalog (project records) · Actual results (project records)

## Transactions, idempotency and concurrency

All routines claim a receipt before domain locks. The guarded write paths follow the approved customer, station, port, vehicle, technician and tariff-family order as applicable, followed by domain and financial records and audit appends. Tested replay returned the same reference and timestamp, while a changed input on the same key returned 1644 with `REQUEST_CONFLICT`. A normal business rejection preserved its decision receipt and audit without committing invalid domain writes. The forced duplicate-key error during tariff publication rolled back the earlier version-close update and left neither receipt nor audit. Invoking a public routine inside an existing caller transaction returned 1568 before taking ownership. Full transcripts (project records)

- **187 passed, zero failed and zero blocked in the final operational run.** The suite contains 83 ordinary success assertions, 49 other business outcomes, four expected SQL rejections, 44 state assertions and seven two-client race assertions. The business outcomes include two accepted alternatives, a reading replay and clearance with a remaining blocker, along with refusals or review-required decisions. Operational result CSV (project records)
- **Seven race probes passed.** A same-port race produced one confirmed booking, an identical-key race produced one effect and one replay, and simultaneous requests at distinct ports produced one claim for the same EV. Payment request and resolution races produced one successful capture. Competing refunds reserved only 0.60 CNY against a 1.01 CNY capture. A fault-versus-start race preserved its active block and safe session state. Final rows were checked independently. Concurrency and final state transcripts (project records)
- The final run observed five 1213 deadlock victims in the race probes. Each affected call retried with the same key and reached its expected final outcome. A separate fixture station lock produced 1205 after roughly one second. The timed-out call left no receipt and the same request then succeeded after release. The suite also observed 1062, 1568 and 1644. Neither the callers nor the SQL routines automatically replayed an uncertain transport or commit outcome. Native diagnostics (project records) · [InnoDB error handling](https://dev.mysql.com/doc/refman/8.0/en/innodb-error-handling.html)

## Verification and cleanup

| Inventory | Before Phase 5.4 | After Phase 5.4 |
| --- | ---: | ---: |
| Base tables | 32 | 32 |
| Columns | 199 | 199 |
| Primary keys | 32 | 32 |
| Secondary unique keys | 17 | 17 |
| Foreign keys | 43 | 43 |
| Enforced CHECK constraints | 176 | 176 |
| Integrity indexes | 77 | 77 |
| Stored procedures | 0 | 22 |
| Tables containing records | 0 | 0 |

The suite checked exact row counts before fixture writes and after each operational scenario and declarative regression case. The harness cleaned only the fixture ID and request-key cohort in reverse FK order. The before and after `SHOW CREATE TABLE` digest matched the preflight and Phase 5.3 baselines. The schema verifiers retained column, key, constraint, index and table metadata. The final visible inventory contained no unexpected views, triggers or generated columns. The account's event visibility remains limited. Phase 5.2 documented zero scheduled events through its authorized evidence. Before state (project records) · Operational cleanup (project records) · After state (project records) · Final Layer 9 (project records) · Phase 5.2 final review (project records)

The original university report template retained SHA-256 `72DE6B50226A78BC51B30CC5913F0774C3C199E2092CF0F5C486D13AC4A30468`.

## Corrections and remaining scope

An early test incorrectly expected six audit and receipt rows. The verified result was five because replay and a conflicting reuse create no additional committed receipt. A subsequent race surfaced a real 1213 error, which prompted the bounded same-key retry and explicit verification of committed outcomes. Code review caught two gaps in newly installed procedures. Fault clearance needed to reject active linked work, and technician assignment and work start needed to check the existing eligibility flag. Both scoped routine corrections were deployed and retested. Early assertion (project records) · Initial race evidence (project records) · Clearance correction (project records) · Technician correction (project records)

The dedicated account retains direct table writes. Human and service authority and safety-evidence verification rely on the trusted caller until runtime access controls are authorized. Due session transitions and expiry are callable and tested; the phase does not supply an autonomous timer. Operational smoke tests cover selected interleavings. Comprehensive concurrency remains assigned to Phase 5.6, with analytics, benchmarks, dataset generation and external integrations outside this phase. Operational instructions (project records)
