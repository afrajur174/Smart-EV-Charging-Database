# Normalization analysis

All relations have atomic data values and no repeated groups in columns. The [FD analysis](FUNCTIONAL_DEPENDENCIES.md) evaluates each alternate key as well as its primary key. Under the identified dependencies 30 relations meet BCNF. Two intentionally redundant financial relations have qualified results below. There is no claim about unmodeled semantics.

| Relation | 1NF | 2NF | 3NF | BCNF |
| --- | --- | --- | --- | --- |
| regions | Pass | Pass | Pass | Pass under stated FDs |
| operators | Pass | Pass | Pass | Pass under stated FDs |
| connector_types | Pass | Pass | Pass | Pass under stated FDs |
| stations | Pass | Pass | Pass | Pass under stated FDs |
| charging_ports | Pass | Pass | Pass | Pass under stated FDs |
| station_status_history | Pass | Pass | Pass | Pass under stated FDs |
| port_status_history | Pass | Pass | Pass | Pass under stated FDs |
| users | Pass | Pass | Pass | Pass under stated FDs |
| vehicle_models | Pass | Pass | Pass | Pass under stated FDs |
| vehicle_model_connectors | Pass | Pass | Pass | Pass under stated FDs |
| vehicles | Pass | Pass | Pass | Pass under stated FDs |
| vehicle_ownerships | Pass | Pass | Pass | Pass under stated FDs |
| tariffs | Pass | Pass | Pass | Pass under stated FDs |
| tariff_versions | Pass | Pass | Pass | Pass under stated FDs |
| reservations | Pass | Pass | Pass | Pass under stated FDs |
| fault_events | Pass | Pass | Pass | Pass under stated FDs |
| maintenance_tasks | Pass | Pass | Pass | Pass under stated FDs |
| technicians | Pass | Pass | Pass | Pass under stated FDs |
| fault_blocks | Pass | Pass | Pass | Pass under stated FDs |
| charging_sessions | Pass | Pass | Pass | Pass under stated FDs |
| meter_segments | Pass | Pass | Pass | Pass under stated FDs |
| session_energy_records | Pass | Pass | Pass | Pass under stated FDs |
| metering_anomalies | Pass | Pass | Pass | Pass under stated FDs |
| session_energy_assessments | Pass | Pass | Pass | Pass under stated FDs |
| assessment_readings | Pass | Pass | Pass | Pass under stated FDs |
| assessment_anomalies | Pass | Pass | Pass | Pass under stated FDs |
| session_charges | Pass | Exception¹ | Exception¹ | Exception¹ |
| payment_methods | Pass | Pass | Pass | Pass under stated FDs |
| payments | Pass | Pass | Exception² | Exception² |
| refunds | Pass | Pass | Pass | Pass under stated FDs |
| audit_logs | Pass | Pass | Pass | Pass under stated FDs |
| operation_requests | Pass | Pass | Pass | Pass under stated FDs |

¹ The issued charge keeps the fixed policy code for traceability. Under the formal definition in which the empty determinant is a proper subset, the invariant code is a partial dependency even with a single-column key. Omitting that constant yields the usual singleton-key 2NF result. The operands determine amount by the fixed arithmetic rule, so retaining amount is also a strict 3NF and BCNF exception.  
² A payment attempt belongs to an immutable charge. Full requested amount depends on that charge, which may have several attempts. This is transitive and violates 3NF and BCNF. The attempt's primary and alternate keys are both single-attribute keys and there is no constant dependence.

## Decomposition examples

Each example treats the initial wide projection as an analytical thought experiment. It explains the design choice without assuming that an existing VoltGrid relation needs repair. For the binary lossless test, the common attributes must functionally determine at least one resulting projection. Dependency preservation below applies to the identified local FDs. The stated business constraints remain separate.

| Domain | Wide representation and dependencies | Result and losslessness | Dependency preservation and anomaly avoided |
| --- | --- | --- | --- |
| Infrastructure | A port row with region, operator and connector descriptions. Port identity or station/code determines port properties. Station identity determines region/operator; those lookups and connector ID determine their descriptions. | Split into charging_ports, stations, regions, operators and connector_types. Each join uses a referenced key. Every required FK is complete. | Determinants remain in their own relations. Renaming a city or connector requires one update; a station and its parents can exist without ports. |
| Vehicle ownership | Repeat owner label, EV model or capacity per effective ownership start. Vehicle ID determines its variant, model ID determines variant attributes, and user ID determines current account metadata. | Use vehicle_ownerships, vehicles, vehicle_models and users. Interval rows link to exactly one vehicle and customer. Pair-scoped model connector support has its own bridge. | Keys retain ownership and compatibility FDs. Exclusive overlap and transfers remain temporal transaction checks. A transfer leaves both histories intact. |
| Sessions and metering | A repeated reading-by-assessment projection repeats session, register, approval and billed facts. Session ID determines lifecycle. The scoped observation and assessment revision each determine their own facts, and membership determines use. | Separate sessions, raw records, segments, assessments and evidence bridges. Links contain the shared session scope and each identified parent key. A left join on optional evidence preserves sessions or assessments with no children. Joining independently repeated fact sets without a bridge would multiply facts. | Local FDs are preserved in each fact relation. Membership snapshots support replay and late arrivals without editing a billed revision. Same-session evidence and acceptance are enforced separately. |
| Tariffs | Repeat operator and connector scope with every rate. Family ID or operator/connector determines scope, and family plus effective start identifies rate terms. | Split tariffs and tariff_versions. The common family ID determines the family projection. | Scope and price determinants stay local; publication overlap and availability are separate. An operator-label revision or successor tariff cannot overwrite historical price bindings. |
| Billing, payments and refunds | A combined collection record repeats charge for each attempt and capture per refund. Session ID determines charge, attempt ID or token determines attempt, and refund ID or token determines refund request. | Use separate charge, payment and refund facts, with parent key joins. Billed energy belongs to the immutable charge. Retain specified controlled snapshots. | Charges can exist before payments and payments before refunds. Avoid duplicating charge and capture facts when aggregating refunds. Enforce capture exclusivity and refund headroom transactionally. The two controlled redundancies remain visible. |
| Faults and maintenance | A single fault/work row repeats fault classification across work and intervals and stores technician region per task. Incident ID determines it, interval identity determines its blocking span, and technician ID determines home region. | Separate incidents, blocks, tasks and technicians. A task retains its own target and may link a fault. Use outer joins for independent preventive work and faults without tasks. | Keep local FDs in each relation. Causal target equality and simultaneous block unions remain cross-table validation. Clearing an interval leaves other blockers and work history intact. |

The conceptual associations are decomposed without discarding facts. Losslessness refers to reconstructing the same specified fact projection via key joins at its original grain. A full cross-product of unrelated one-to-many histories is a different report and can double count. See [controlled redundancy](CONTROLLED_REDUNDANCY.md) for the proposed exceptions and enforcement.
