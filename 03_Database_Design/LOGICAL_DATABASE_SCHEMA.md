# VoltGrid logical relational schema

Design, Implementation and Performance Optimization of a Smart EV Charging Network Management Database Based on MySQL.

Target MySQL 8.0 with InnoDB. This logical design follows the verified Phase 3.1 baseline of 27 conceptual entities and 37 direct conceptual relationships. It contains **32 relations and 43 foreign-key paths**. Every conceptual entity has a corresponding relation. Logical counts differ because evidence and time intervals now have explicit row identities and some conceptual associations are derived. The relational catalog defines the complete projection. The data dictionary specifies every field.

| Relation | Subsystem | Purpose | Primary key | Alternate candidate keys |
| --- | --- | --- | --- | --- |
| regions | Infrastructure | Reporting cities | (region_id) | (region_code) |
| operators | Infrastructure | Station operator and tariff publisher | (operator_id) | (operator_code) |
| connector_types | Infrastructure | Shared connector standards | (connector_type_id) | (connector_code) |
| stations | Infrastructure | Station with fixed reporting region and operator | (station_id) | (station_code) |
| charging_ports | Infrastructure | Bookable connector at a station | (port_id) | (station_id, port_code) |
| station_status_history | History | Effective administrative status intervals | (station_id, effective_from) | None |
| port_status_history | History | Effective administrative status intervals | (port_id, effective_from) | None |
| users | Customers | Synthetic account and current eligibility | (user_id) | (user_code) |
| vehicle_models | Customers | Vehicle variant and capacity | (model_id) | (model_code) |
| vehicle_model_connectors | Customers | Model to connector compatibility bridge | (model_id, connector_type_id) | None |
| vehicles | Customers | Individual simulated vehicle | (vehicle_id) | (vehicle_code) |
| vehicle_ownerships | Customers | Effective customer and vehicle authorization | (ownership_id) | (vehicle_id, valid_from) |
| tariffs | Billing | Stable family for one operator and connector | (tariff_id) | (operator_id, connector_type_id) |
| tariff_versions | Billing | Flat effective price terms | (tariff_version_id) | (tariff_id, effective_from) |
| reservations | Reservations | Port booking under historic vehicle entitlement | (reservation_id) | None |
| fault_events | Maintenance | Station or port incident and detection provenance | (fault_id) | None |
| maintenance_tasks | Maintenance | Scheduled or actual work with a target | (task_id) | None |
| technicians | Maintenance | Assignable synthetic technician | (technician_id) | (technician_code) |
| fault_blocks | Maintenance | Effective blocking periods for an incident | (fault_id, block_from) | None |
| charging_sessions | Operations | Admitted startup and charging lifecycle | (session_id) | None |
| meter_segments | Operations | Verified counter epoch within a session | (session_id, segment_no) | None |
| session_energy_records | Operations | Immutable raw canonical observations | (session_id, reading_no) | (session_id, event_token) |
| metering_anomalies | Operations | Exception evidence and review disposition | (session_id, anomaly_no) | None |
| session_energy_assessments | Operations | Versioned accepted energy and decision | (session_id, revision) | None |
| assessment_readings | Operations | Exact reading membership for an assessment | (session_id, revision, reading_no) | None |
| assessment_anomalies | Operations | Anomaly decisions considered by an assessment | (session_id, revision, anomaly_no) | None |
| session_charges | Billing | Immutable issued CNY bill for a session | (session_id) | None |
| payment_methods | Billing | Allowed synthetic payment method categories | (method_id) | (method_code) |
| payments | Billing | Idempotent simulated payment attempt | (payment_id) | (attempt_key) |
| refunds | Billing | Idempotent refund against a capture | (refund_id) | (refund_key) |
| audit_logs | History | Append-only attributed operational history | (audit_id) | None |
| operation_requests | History | Durable trusted mutation receipt and replay guard | (operation_code, request_key) | None |

## Additional relations and derived links

| Addition | Reason |
| --- | --- |
| meter_segments | Explicit, scoped reset boundaries and counter epochs. |
| assessment_readings | Exact many-to-many reading membership, including role, frozen per assessment revision. |
| assessment_anomalies | Exact reviewed anomaly set and historical dispositions for a revision. |
| fault_blocks | One incident can gain, change or lose a block over time without rewriting detection history. |
| operation_requests | Durable trusted mutation outcomes and replay identity across timeouts and ambiguous commits. |

Conceptual R32 (session to issued charge) is enforced by the charge's session-identity primary key and reached through its same-session assessment foreign key. No second direct FK is needed. Logical actor and receipt target references are typed evidence attributes. They are deliberately outside the FK graph.

Reservation admission is synchronous under the authoritative guards. The request receipt covers transient admission; the booking records its decided state. Connector bridges resolve model–connector M:N. Ownership resolves customer–vehicle M:N across history with exclusive owner at an instant. Tariff families resolve operator–connector scope. Reservations and charging sessions resolve historical port-to-ownership activity. Assessment junctions resolve exact evidence membership. Analytics uses derived queries and adds no base relation.

See [table definitions](../04_SQL/02_Tables), [relationships](LOGICAL_SUBSYSTEM_ER_DIAGRAMS.md), and [constraint checks](../04_SQL/10_Testing/004_verify_checks.sql).
