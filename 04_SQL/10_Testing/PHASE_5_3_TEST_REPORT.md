# VoltGrid Phase 5.3 test report

**Complete on 2026-12-09 CST.** The final run executed all 647 planned cases on MySQL 8.0.46. All 118 positive cases and all 529 expected-rejection cases passed. No cases failed or were blocked in the final run. The deployed schema matched its pre-test state and every table was empty at the end. Phase 5.4 is ready for owner review and explicit approval. Run summary (project records) · Per-case results (project records)

## Environment and method

The native CLI connected over TCP to `127.0.0.1:3306` using login path `voltgrid`, authenticated as `voltgrid_dev@localhost`, and selected `voltgrid`. The initial session reported `REPEATABLE-READ`, `SYSTEM` time zone and foreign-key checks `1`. Each test used session UTC `+00:00`. SQL mode was `ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION`. The PowerShell execution policy was Restricted. Python 3.15.2 invoked the standard client without loading PowerShell scripts or changing host or server configuration. Initial session (project records) · Identity and grants (project records)

Each test created deterministic fixtures in its own InnoDB transaction. The runner required the expected output and rollback marker for successes. For rejections it required the MySQL code at the targeted statement, the named diagnostic where exposed, a nonzero client exit and no completion marker. A new connection checked all 32 exact row counts after each test. The case catalog records prerequisite data and expected outcomes, and the transcripts retain setup and target SQL, stdout, stderr, exit code and cleanup result. Plan (project records) · Case catalog (project records) · Transcripts (project records)

## Declarative coverage

| Rule | Verified behavior |
| --- | --- |
| Primary keys | All 32 tables accepted a valid row. Duplicate primary keys, including all 11 composite keys, returned 1062 and identified `PRIMARY`. Explicit NULL tests included every required primary-key column. |
| Foreign keys | All 43 accepted valid references. For each path, the missing-parent insert, referenced-parent delete and referenced-key update were rejected. All seven composite mismatches retained the leading component and supplied a missing tuple. All 11 nullable paths accepted NULL in a valid row state. |
| Secondary unique keys | All 16 alternate unique keys and the fulfillment unique key rejected a duplicate with a distinct primary key. Two NULL fulfillment values were accepted in the same transaction. |
| Required columns and defaults | All 158 explicit NULL probes returned error 1048 for the intended column. Three omissions without defaults returned 1364. Three omissions with defaults stored the declared values. |
| CHECK constraints | 176 of 176 named probes returned 3819 and the targeted constraint name. The valid fixtures exercised each table's CHECKs. Six additional temporal and target probes also returned 3819. Both fault and maintenance XOR predicates rejected no target and dual targets. |

The development account returned generic FK errors 1216 and 1217. MySQL did not include a constraint name in those 129 diagnostics. The evidence ties each rejection to its targeted path through the deployed FK definitions, the successful reference control and the isolated fixture and mutation. A static review of the 86 parent restriction fixtures found only the intended blocking reference in each case. The initial run stopped at the first 1216 because the harness expected the detailed 1452 form. Its cleanup passed. The harness then explicitly recognized the documented generic forms and ran all FK probes and the full suite. No deployed schema defect was found. FK definitions (project records) · Initial run (project records) · [MySQL error reference](https://dev.mysql.com/doc/mysql-errors/8.0/en/server-error-reference.html)

Some zero-valued FK mutations also lacked a legal parent under the positive-key rules. Each accepted probe returned the intended CHECK name before any FK rejection. A negative charge amount also contradicts the billing expression when energy and rate are valid. MySQL named `ck_session_charges_amount_cny` in that test, but the two conditions cannot be made independent with otherwise valid operands. Constraint coverage matrix (project records) · Named diagnostics (project records)

## Boundaries and exact decimals

- Identifier 1 and unsigned INT maximum 4294967295 succeeded. Overflow and the negative unsigned identifier returned 1264. Strings at the 32-character code and 96-character name limits were accepted. An extra character returned 1406. The named format constraints rejected malformed business keys.
- A zero tariff and a formula-consistent zero issued amount were accepted. The tested negative rates and amounts or nonpositive payment and refund values were rejected by their named CHECKs. The maximum rate `999999.9999` and maximum energy `999999999.999` were accepted. Values outside the tested DECIMAL ranges returned 1264.
- MySQL accepted excess scale and reported Note 1265 for `0.12345 → 0.1235` on tariff rate, `1.2345 → 1.235` on cumulative energy, and `1.005 → 1.01` on payment amount. The stored values demonstrate rounding even though the diagnostic says data truncated. The suite also accepted a 0.001 kWh reading.
- The 30-minute and 120-minute reservation boundaries and the zero and seven-day horizons passed. The adjacent invalid values one microsecond beyond the limits were rejected by the window CHECK.
- All 10 parity tests matched Python `Decimal` with `ROUND_HALF_UP` and MySQL exact `DECIMAL` with `ROUND(..., 2)`. Exact products of `0.0049000`, `0.0050000` and `0.0051000` settled to `0.00`, `0.01` and `0.01`. Ordinary, zero, larger and maximum-energy inputs also matched. Rounding inputs and results (project records)

## Transaction and cleanup evidence

The multi-statement case saw both fixture records in its session and explicitly rolled back. The savepoint case saw both records before rollback to the savepoint, then saw only the earlier record before the final rollback. A duplicate-key error stopped the client after two successful fixture inserts, returned 1062, and the next connection found no records. This demonstrates cleanup on disconnect after a statement error. It leaves same-session continuation after an unhandled error outside the measured scope. Transaction transcripts (project records)

| Inventory | Before | After |
| --- | ---: | ---: |
| Base tables | 32 | 32 |
| Columns | 199 | 199 |
| Primary keys | 32 | 32 |
| Alternate unique keys | 16 | 16 |
| Fulfillment unique keys | 1 | 1 |
| Foreign keys | 43 | 43 |
| Enforced CHECK constraints | 176 | 176 |
| Integrity indexes | 77 | 77 |
| Tables containing records | 0 | 0 |

Both Layer 9 checks passed. The detailed structural and CHECK result sets matched, and exact `SHOW CREATE TABLE` output for all 32 InnoDB tables had the same SHA-256 digest on both sides. Phase 5.2 supplied the predicate equivalence review. The Phase 5.3 inventory showed no unexpected views, routines, triggers or generated columns. Scheduled-event visibility remains limited on the dedicated account. The Phase 5.2 owner screenshot documents zero events, and Phase 5.3 ran no object-creation statements. Foreign-key checks were still enabled. Every cleanup query found all 32 tables empty, which proves no baseline or fixture rows remained to compare. Before state (project records) · After state (project records) · Final Layer 9 (project records) · Scheduled-event evidence (project records)

The original university report template matched the recorded SHA-256 digest `72DE6B50226A78BC51B30CC5913F0774C3C199E2092CF0F5C486D13AC4A30468`.

## MySQL diagnostics observed in the final suite

| Code | SQLSTATE or level | Meaning | Cases |
| --- | --- | --- | ---: |
| 1048 | 23000 | Required column given NULL | 158 |
| 1062 | 23000 | Duplicate primary or unique key | 50 |
| 1216 | 23000 | Missing referenced row | 43 |
| 1217 | 23000 | Referenced parent delete or key update restricted | 86 |
| 1264 | 22003 | Numeric value out of range | 5 |
| 1265 | Note | Excess scale rounded on storage | 3 |
| 1364 | HY000 | Required field omitted without a default | 3 |
| 1406 | 22001 | String exceeds declared length | 2 |
| 3819 | HY000 | Named CHECK violated | 182 |

The three notes are part of successful precision cases. The complete result data is retained in the CSV (project records).

## Remaining procedural integrity and readiness

Phase 5.3 verifies declarative integrity and baseline transaction behavior. Guarded write paths still need to enforce ownership and booking overlap, compatible session startup, lifecycle transitions, coherent meter segments and assessment eligibility, settlement cutoff and immutable issued charges, capture and refund ceilings, fault and maintenance blocking, authorization, request replay and audit, locking, recovery and concurrency. Reporting reconciliation and performance evaluation require their later phases. The Phase 5.3 database and test evidence are ready as the Phase 5.4 baseline. Phase 5.4 remains pending explicit approval. [Transaction design](../../03_Database_Design/TRANSACTION_DESIGN.md) · [Phase 5.4 plan](../../01_Project_Planning/DEVELOPMENT_ROADMAP.md#recommended-phase-54-implementation-and-testing-plan)
