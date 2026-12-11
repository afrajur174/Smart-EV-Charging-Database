# VoltGrid Phase 5.6 functional and concurrency testing

**Completed on 2026-12-09 CST.** Phase 5.5 closed after the owner accepted the restricted analyst limitation. Phase 5.6 combined the 187 passing operational assertions from the unchanged procedure baseline with six targeted tests on the final schema. All 32 base tables were empty before and after the new run, and the final inventory matched all 53 reviewed objects. [Phase 5.5 closeout](PHASE_5_5_COMPLETION_REPORT.md) Prior operational assertions (project records) New run summary (project records) Final object verification (project records)

## Functional and concurrency coverage

| Workflow | Reused results | Additional Phase 5.6 result |
| --- | --- | --- |
| Ownership and reservations | `ownership_tariff` and `reservation_and_eligibility` verified exclusive ownership transfer, binding bookings and eligibility. `P54-RACE-01–05` recorded one confirmation in a same-port conflict and one effect for an identical request. | `P56-STATION-RESERVATION` verified rollback of a booking whose station lock timed out. `P56-SESSION-RECONCILIATION` verified that the same ownership and port link a fulfilled booking to its completed session. |
| Charging admission and metering | `charging_lifecycle`, `reserved_start_and_timeout`, `admission_boundaries` and `P54-RACE-06–07` verified admission and at most one claim for the same EV at two ports. `metering_and_issuance`, `manual_metering` and `meter_boundaries` verified readings, assessment and cutoff behavior. | `P56-STATION-CHARGING` verified rollback under station contention. The reconciled session linked the bound meter's 1.005 kWh reading to its accepted assessment. |
| Tariff, billing, payment and refund | `ownership_tariff`, `metering_and_issuance`, `payment_and_refund` and `zero_value_payment` verified tariff binding, monetary rounding and simulated financial outcomes. `P54-RACE-08–12` recorded one successful capture and safe competing refunds. | The two payment probes verified contention on a shared receipt key and on the issued charge. The session reconciliation verified 1.005 kWh at 1.0000 CNY/kWh, a rounded 1.01 CNY bill, a successful 1.01 CNY capture and a 0.01 CNY refund, leaving 1.00 CNY net. |
| Faults and maintenance | `faults_and_maintenance` and `P54-RACE-13–16` verified critical interruption, overlapping blocks, technician and clearance decisions, and the fault-versus-start invariant. | This phase reused those successful operations and verified that their schema and procedure baseline remained in place. |
| Rollback and idempotency | `P54-TX-01–11` verified lock-timeout recovery, duplicate-key rollback after a tariff update and rejection of an already active caller transaction. | Four lock waits left the same connection idle, with zero surviving receipts, audits or domain rows. `P56-RECEIPT-REPLAY-ROLLBACK` verified one matching replay and exact `1644 REQUEST_CONFLICT` for a different digest, followed by rollback of the receipt and audit together. |

All six Phase 5.6 results (project records) Native SQL and client transcripts (project records)

## Isolation and reproducibility

The runner uses MySQL 8.0.46 at `127.0.0.1:3306`, schema `voltgrid` and the native `voltgrid` login path as `voltgrid_dev@localhost`. It verifies the server identity, all 53 named objects, the stored baseline digest, zero rows, and enabled FK and unique checks before writing. Transaction and lock settings are scoped to each test session.

- Reservation and charging workers use separate connections behind a station lock held by a third connection. The holder confirms acquisition before workers start. The setup commits only explicitly allowlisted mutable topology and ownership rows. Cleanup removes those exact primary keys in reverse dependency order and checks all 32 counts.
- The issued-charge fixture, payment receipt fixture, replay and reconciliation use caller-controlled rollback transactions. An independent connection confirmed the uncommitted charge and receipt were invisible. The suite leaves history guards active throughout and uses no administrative DDL.
- Workers use a one-second session lock timeout. The diagnostic continuation requires the intended native error at the `CALL` and verifies the connection is idle before the harness issues its own rollback. The first run observed one genuine `1213` while both station workers ended cleanly. The original check expected only `1205`. The final assertion allows an exact `1213` only in the shared-station case, requires at least one `1205`, and requires zero residue in both workers. The successful run observed four `1205` errors. Neither run altered the base-table definitions.

```powershell
python.exe -B 04_SQL/10_Testing/Phase_5_6/test_guarded_concurrency.py
```

First-run deadlock and cleanup evidence (project records) Final before snapshot (project records) Final after snapshot (project records)

The earlier committed winner-and-loser outcomes remain evidence for the unchanged write procedures. The final-schema run adds contention, error handling and rollback evidence, plus a reconciled fixture spanning the complete charging and billing chain. A repeat of committing financial or fault workflows under final DELETE protection would need separately approved disposable isolation. Restricted analyst reporting remains the accepted academic limitation. Phase 5.7 awaits authorization.
