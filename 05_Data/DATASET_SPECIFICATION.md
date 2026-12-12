# VoltGrid synthetic dataset specification

This file preserves the approved targets and provisional ancillary budgets. The completed generator, configured tiers and measured outcomes are documented separately. [Generation guide](README.md) [Phase 6 report](PHASE_6_COMPLETION_REPORT.md)

All records will be synthetic. The city names are reporting labels for a fictional single-operator network. No actual infrastructure statistics or collected measurements are implied.

## Authorized station and port allocation

| City | 2-port stations | 3-port stations | 4-port stations | 6-port stations | Stations | Ports |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Shanghai | 26 | 22 | 21 | 11 | 80 | 268 |
| Beijing | 24 | 18 | 19 | 9 | 70 | 232 |
| Shenzhen | 20 | 16 | 16 | 8 | 60 | 200 |
| Nanjing | 17 | 13 | 13 | 7 | 50 | 167 |
| Hangzhou | 13 | 11 | 11 | 5 | 40 | 133 |
| **Total** | **100** | **80** | **80** | **40** | **300** | **1,000** |

Station rows sum to 80, 70, 60, 50 and 40. Weighted row totals are 268, 232, 200, 167 and 133. The station-class columns sum to 100, 80, 80 and 40. Their contributions are 200, 240, 320 and 240 ports, yielding 300 stations and exactly 1,000 ports. The mean is 3.33 ports per station.

## Entity targets for the 100,000-session reference scale

The retained minima and counts are the project targets. Values for ancillary entities are generation proposals, stated at the reference scale. A final count follows logical design and a generator pilot.

| Conceptual entity | Target | Allocation or capacity check |
| --- | ---: | --- |
| regions | 5 | One per named city. |
| operators | 1 | One simulated operator for the entire network. |
| stations | 300 | Exact regional matrix above. |
| connector_types | 3 | Proposed simulated types with a mix of AC and DC capabilities. |
| charging_ports | 1,000 | Exact weighted totals above. |
| users | 5,000 | Synthetic IDs. Include customers who own zero EVs and customers with multiple EVs. |
| vehicle_models | 30 | Proposed distinct variants. |
| vehicle_model_connectors | 45 | At least one pair per model. Example mix is 15 with one supported type and 15 with two. |
| vehicles | 2,000 | One model per EV. |
| vehicle_ownerships | 2,200 | 2,000 initial associations plus 200 completed transfers. No overlapping ownership or transfers during active charging or binding bookings. |
| charging_sessions | ≥100,000 | At the reference scale, 95,000 completed, 3,000 interrupted and 2,000 failed or canceled after valid initiation. Keep requests rejected before valid initiation in audit only. |
| session_energy_records | ≥200,000 | 15-minute cadence plus required boundaries. Illustrative clean profile yields 346,000 records before anomaly fixtures. |
| session_energy_assessments | 100,000 | One initial assessment per 98,000 charging sessions plus 2,000 review revisions. Aim for 97,000 sessions with accepted outcomes at the dataset cutoff. |
| metering_anomalies | 3,000 | Include gaps, resets, abnormal values, duplicate conflicts and late-reading dispositions. Maintain a subset still unresolved at cutoff. |
| reservations | 40,000 | Aim for 30,000 fulfilled and 10,000 distributed across expired, canceled and rejected states. Fulfillments remain one-to-one with sessions, including interruptions. |
| tariffs | 3 | One proposed family per simulated connector type for the single operator. |
| tariff_versions | 12 | Four nonoverlapping effective versions per family across the simulated period. Bind exactly one version at actual start. |
| session_charges | 96,000 | At most one per session and only from the 97,000 accepted outcomes. Leave some accepted assessments unissued at snapshot. |
| payment_methods | 3 | Synthetic method categories. No account or card details. |
| payments | 104,000 | Aim for 92,000 successful captures across distinct issued charges and 12,000 definitive unsuccessful or unresolved attempts. Keep at most one potentially capturing attempt per charge at a time. |
| refunds | 2,500 | Aim for 2,200 successful requests and 300 failed, canceled or reserved pending requests. Include full and partial refunds against successful captures only. |
| technicians | 100 | Home-region counts of 27, 23, 20, 17 and 13 in matrix order. |
| fault_events | 3,000 | Include station and port incidents, late detection and concurrent blocks. Include causal links for a subset of interrupted sessions. |
| maintenance_tasks | ≥5,000 | Example 3,500 preventive and 1,500 corrective tasks. Preserve assignment and plan windows. No technician has overlapping active tasks. |
| station_status_history | 450 | 300 opening intervals and 150 administrative changes, with nonoverlapping intervals. |
| port_status_history | 1,600 | 1,000 opening intervals and 600 administrative changes, with nonoverlapping intervals. |
| audit_logs | ≥500,000 | Event-driven estimate at this scale. Log governed transitions, eligibility changes, rejected requests and corrections across four actor kinds. |

The provisional physical estimate is about **27 core tables** if these concepts map individually. Normalization may combine derived relationships or introduce implementation-specific structures. There is no fixed count.

## Metering arithmetic and date ranges

Use a fixed 12-month synthetic operating period, retain related records through the dataset period, and define a documented observation tail for settlement and captures after period end. Generate in UTC and use China Standard Time for local demand and reporting. For illustration, 98,000 charging sessions contribute 196,000 boundary readings. Let 60,000 sessions run 45 minutes, 30,000 run 30 minutes, and 8,000 run 10 minutes. Required strictly interior readings then total 60,000 × 2 + 30,000 × 1 + 8,000 × 0 = 150,000. The sum is 346,000. Model plausible variation and confirm the 200,000-record floor after omissions. An interrupted session still needs boundary readings for automatic billing.

At the reference scale, means are 50 sessions per registered EV, 100 per port, and 50 maintenance tasks per technician. These averages allow skew and inactive entities. The illustrative charging profile occupies about 61,333 port-hours (3,680,000 minutes) against about 8.76 million nominal port-hours in a 365-day year before outages. Placement must still satisfy conflicts at individual ports and for each EV. Simulate stronger demand for some stations, local peaks and varied maintenance and fault duration. The reservation and payment counts are targets, with status choices conditional on available eligible events rather than independent draws.

## Generation and validation plan

Generate master data and sets of deterministic IDs, then administrative histories, ownership intervals, tariff versions, maintenance and fault windows, and conflict-free bookings and sessions with authorized ends. Add meter evidence, versioned assessments, issued charges, payment attempts, refunds and event-derived audit records in legal order. Fault occurrences may precede detection but operational blocks may not. Ensure expected reading cadence and power bounds, fixed decimal precision, payable status, refund headroom, technician home region and task nonoverlap. Reconcile gross capture, refund and net revenue by the project date conventions. Preserve complete linked fixtures at every scale.

Use accepted data for benchmark equivalence and a separate deliberately invalid fixture pack for rejection tests. Validate identifiers, referential completeness, every geographic total, counts and status mix, compatible connectors, interval limits, no competing occupancy or overlapping reservations, cutoff handling, one current ownership, one issued charge and capture per eligible scope, and that no refund exceeds its capture. Record seeds, generator versions, parameters, distributions, effective intervals, exception counts and hashes after generation. The mandatory benchmark tiers are 10,000, 50,000 and 100,000 sessions. Consider 1,000,000 only after a storage, generation-time and workload feasibility check.

## Phase 4 logical targets and feasibility

The table above retains the approved conceptual allocation and all core targets. The logical schema maps all 27 concepts and adds the following proposed capacity budgets at 100,000 sessions. These are planning values, not generated data.

| Added relation | Proposed budget | Reason |
| --- | ---: | --- |
| meter_segments | About 98,500 | One starting epoch for 98,000 actual charging sessions plus about 500 independently evidenced resets. |
| assessment_readings | Up to 400,000 | Membership for roughly 346,000 clean observations plus repeated membership in revised assessments. |
| assessment_anomalies | About 3,500 | Reference most anomaly evidence and retain additional associations for re-review. |
| fault_blocks | About 1,800 | Allow nonblocking events and additional effective spans for some escalations or clearance. |
| operation_requests | About 1,000,000 | Plan for guarded mutations, meter ingest decisions, scheduled transitions and replay-safe collection. Adjust after simulation planning. |

Audit capacity must cover all policy-required events and must be raised beyond the earlier floor where the receipt workload warrants it. Use the logical estimate of 32 relations as the current design, with implementation-specific structures assessed later. Maintain a consistent generator seed and ordering, preserve scoped reading/event identities, compute power and timestamps from evidenced intervals, and keep optional stress scale conditional on capacity. Populate valid temporal scopes before dependent records. Generate separate negative fixtures for rejection tests in an authorized phase. Use the Phase 5.1 approved simulation timing and power settings when generation is authorized; see the [logical schema](../03_Database_Design/LOGICAL_DATABASE_SCHEMA.md).
