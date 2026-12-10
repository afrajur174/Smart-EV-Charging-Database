# VoltGrid analytical query catalog

All queries use the trusted developer CLI against the committed 100k synthetic reference tier. Timestamps in stored fields are UTC. Calendar groups marked local use China Standard Time. Each result has a complete TSV and a representative sample below. [Run evidence](evidence/analytics_results.json)

## Network

### VG07-01 Regional infrastructure inventory

Count stations, ports and nameplate capacity by region. Outer joins retain regions with no installed equipment.

Tables used include charging_ports, regions, stations. The query returned 5 rows. The sum:ports check reconciled observed 1000 with expected 1000. [SQL](analytics/VG07-01.sql) [Complete result](evidence/outputs/VG07-01.tsv)

| region_code | stations | ports | rated_kw |
| --- | --- | --- | --- |
| BEI | 70 | 232 | 15809.000 |
| HAN | 40 | 133 | 8766.000 |
| NAN | 50 | 167 | 11659.000 |

### VG07-02 Station-size mix

Classify stations by deployed port count using a station-level CTE. This distinguishes site size from regional totals.

Tables used include charging_ports, stations. The query returned 4 rows. The sum:stations check reconciled observed 300 with expected 300. [SQL](analytics/VG07-02.sql) [Complete result](evidence/outputs/VG07-02.tsv)

| port_count | stations |
| --- | --- |
| 2 | 100 |
| 3 | 80 |
| 4 | 80 |

### VG07-03 Connector and rated-power inventory

Summarize the supply mix by charging mode and connector with min, mean and max output.

Tables used include charging_ports, connector_types. The query returned 3 rows. The sum:ports check reconciled observed 1000 with expected 1000. [SQL](analytics/VG07-03.sql) [Complete result](evidence/outputs/VG07-03.tsv)

| mode | connector_code | ports | minimum_kw | mean_kw | maximum_kw |
| --- | --- | --- | --- | --- | --- |
| ac | AC | 333 | 7.000 | 13.36 | 22.000 |
| dc | DC_A | 334 | 50.000 | 95.24 | 150.000 |
| dc | DC_B | 333 | 50.000 | 96.73 | 150.000 |

### VG07-04 Current station administrative state

Group the latest open-ended station states by region and count sites outside service.

Tables used include regions, station_status_history, stations. The query returned 5 rows. The sum:stations check reconciled observed 300 with expected 300. [SQL](analytics/VG07-04.sql) [Complete result](evidence/outputs/VG07-04.tsv)

| region_code | admin_state | stations |
| --- | --- | --- |
| BEI | in_service | 70 |
| HAN | in_service | 40 |
| NAN | in_service | 50 |

### VG07-05 Recorded port suspension hours

Measure downtime from closed administrative-history intervals. This estimates scheduled status time independent of session activity.

Tables used include charging_ports, port_status_history, stations. The query returned 5 rows. The sum:suspended_seconds check reconciled observed 810000 with expected 810000. [SQL](analytics/VG07-05.sql) [Complete result](evidence/outputs/VG07-05.tsv)

| region_id | affected_ports | suspended_seconds | port_hours |
| --- | --- | --- | --- |
| 1 | 80 | 216000 | 60.00 |
| 2 | 70 | 189000 | 52.50 |
| 3 | 60 | 162000 | 45.00 |

## Customer

### VG07-06 Eligibility and registrations by month

Group registered accounts by local month and eligibility for a simple customer lifecycle view.

Tables used include users. The query returned 2 rows. The sum:users check reconciled observed 5000 with expected 5000. [SQL](analytics/VG07-06.sql) [Complete result](evidence/outputs/VG07-06.tsv)

| local_month | eligibility | users |
| --- | --- | --- |
| 2024-07 | active | 4852 |
| 2024-07 | deactivated | 148 |

### VG07-07 Current EV ownership distribution

Count current vehicles per customer with a left join, including customers who own none.

Tables used include users, vehicle_ownerships. The query returned 3 rows. The sum:vehicles check reconciled observed 2000 with expected 2000. [SQL](analytics/VG07-07.sql) [Complete result](evidence/outputs/VG07-07.tsv)

| vehicle_count | customers | vehicles |
| --- | --- | --- |
| 0 | 3180 | 0 |
| 1 | 1640 | 1640 |
| 2 | 180 | 360 |

### VG07-08 Ownership transfers through the year

Use sequence numbers per vehicle to distinguish transfers from initial registrations.

Tables used include vehicle_ownerships. The query returned 1 rows. The sum:transfers check reconciled observed 200 with expected 200. [SQL](analytics/VG07-08.sql) [Complete result](evidence/outputs/VG07-08.tsv)

| local_month | transfers |
| --- | --- |
| 2025-07 | 200 |

### VG07-09 EV model and connector coverage

Show fleet size by EV model alongside the number of permitted connector types. Pre-aggregation avoids multiplying fleet counts.

Tables used include vehicle_model_connectors, vehicle_models, vehicles. The query returned 30 rows. The sum:vehicles check reconciled observed 2000 with expected 2000. [SQL](analytics/VG07-09.sql) [Complete result](evidence/outputs/VG07-09.tsv)

| model_code | vehicles | compatible_connectors |
| --- | --- | --- |
| SIM_M01 | 72 | 1 |
| SIM_M02 | 74 | 1 |
| SIM_M03 | 62 | 1 |

### VG07-10 Customer charging history

Retrieve one representative customer's July?December history across ownership periods with a range on initiation time.

Tables used include charging_ports, charging_sessions, vehicle_ownerships. The query returned 1 rows. The rows check reconciled observed 1 with expected 1. [SQL](analytics/VG07-10.sql) [Complete result](evidence/outputs/VG07-10.tsv)

| session_id | initiated_at | session_state | port_code | vehicle_id |
| --- | --- | --- | --- | --- |
| 7157 | 2025-07-01 12:03:30.000000 | completed | SIM_P0673 | 1 |

## Reservation

### VG07-11 Reservation outcomes by region

Report fulfilled, expired, canceled and rejected counts and conversion as a proportion of all requests.

Tables used include charging_ports, regions, reservations, stations. The query returned 5 rows. The sum:requests check reconciled observed 40124 with expected 40124. [SQL](analytics/VG07-11.sql) [Complete result](evidence/outputs/VG07-11.tsv)

| region_code | requests | fulfilled | expired | canceled | rejected | fulfilled_pct |
| --- | --- | --- | --- | --- | --- | --- |
| BEI | 9251 | 6978 | 769 | 758 | 746 | 75.43 |
| HAN | 5097 | 3807 | 425 | 449 | 416 | 74.69 |
| NAN | 5962 | 4482 | 495 | 491 | 494 | 75.18 |

### VG07-12 Lead time by outcome

Measure booking lead time in minutes, split by outcome. Rejected and canceled requests remain visible.

Tables used include reservations. The query returned 4 rows. The sum:requests check reconciled observed 40124 with expected 40124. [SQL](analytics/VG07-12.sql) [Complete result](evidence/outputs/VG07-12.tsv)

| booking_state | requests | minimum_minutes | mean_minutes | maximum_minutes |
| --- | --- | --- | --- | --- |
| canceled | 3333 | 60 | 1828.50 | 3600 |
| expired | 3334 | 60 | 1823.49 | 3600 |
| fulfilled | 30124 | 60 | 1826.95 | 3600 |

### VG07-13 Fulfilled reservation-to-session join

Use a correlated existence check to report fulfillment cardinality without materializing a joined metric table.

Tables used include charging_sessions, reservations. The query returned 4 rows. The sum:linked check reconciled observed 30124 with expected 30124. [SQL](analytics/VG07-13.sql) [Complete result](evidence/outputs/VG07-13.tsv)

| booking_state | requests | linked |
| --- | --- | --- |
| canceled | 3333 | 0 |
| expired | 3334 | 0 |
| fulfilled | 30124 | 30124 |

### VG07-14 March reservation outcomes for one station

Show the outcome mix for the inclusive local March start and exclusive April start at station 1.

Tables used include charging_ports, reservations. The query returned 3 rows. The sum:requests check reconciled observed 6 with expected 6. [SQL](analytics/VG07-14.sql) [Complete result](evidence/outputs/VG07-14.tsv)

| booking_state | requests |
| --- | --- |
| expired | 1 |
| fulfilled | 4 |
| rejected | 1 |

### VG07-15 Reservation cancellation by local weekday

Compare cancellation outcomes by booked weekday and include the denominator alongside the rate.

Tables used include reservations. The query returned 7 rows. The sum:requests check reconciled observed 40124 with expected 40124. [SQL](analytics/VG07-15.sql) [Complete result](evidence/outputs/VG07-15.tsv)

| weekday_monday_1 | requests | canceled | cancellation_pct |
| --- | --- | --- | --- |
| 1 | 5557 | 429 | 7.72 |
| 2 | 5596 | 467 | 8.35 |
| 3 | 5923 | 531 | 8.97 |

## Charging

### VG07-16 Regional monthly charging volume

Combine multiple joins with conditional counts, showing Q2 monthly state volumes and actual starts.

Tables used include charging_ports, charging_sessions, regions, stations. The query returned 15 rows. The sum:sessions check reconciled observed 24811 with expected 24811. [SQL](analytics/VG07-16.sql) [Complete result](evidence/outputs/VG07-16.tsv)

| region_code | local_month | sessions | started | interrupted |
| --- | --- | --- | --- | --- |
| BEI | 2025-04 | 1823 | 1791 | 59 |
| BEI | 2025-05 | 1967 | 1920 | 49 |
| BEI | 2025-06 | 1905 | 1877 | 62 |

### VG07-17 Port appointment and walk-in timeline

Retrieve the July?December session history for port 1 in time order, retaining each lifecycle outcome.

Tables used include charging_sessions. The query returned 41 rows. The rows check reconciled observed 41 with expected 41. [SQL](analytics/VG07-17.sql) [Complete result](evidence/outputs/VG07-17.tsv)

| session_id | initiated_at | started_at | terminal_at | session_state | reservation_id |
| --- | --- | --- | --- | --- | --- |
| 21816 | 2025-07-04 06:13:30.000000 | 2025-07-04 06:14:00.000000 | 2025-07-04 07:14:00.000000 | completed | NULL |
| 43831 | 2025-07-07 00:00:30.000000 | 2025-07-07 00:01:00.000000 | 2025-07-07 00:36:00.000000 | completed | 13178 |
| 33616 | 2025-07-08 02:12:30.000000 | 2025-07-08 02:13:00.000000 | 2025-07-08 02:58:00.000000 | completed | NULL |

### VG07-18 Duration by connector and completion outcome

Report duration for sessions that actually started using elapsed seconds and connector family.

Tables used include charging_ports, charging_sessions, connector_types. The query returned 6 rows. The sum:started_sessions check reconciled observed 98028 with expected 98028. [SQL](analytics/VG07-18.sql) [Complete result](evidence/outputs/VG07-18.tsv)

| connector_code | session_state | started_sessions | mean_minutes | longest_seconds |
| --- | --- | --- | --- | --- |
| AC | completed | 30960 | 41.18 | 3600 |
| AC | interrupted | 935 | 26.56 | 2160 |
| DC_A | completed | 31743 | 41.06 | 3600 |

### VG07-19 Hourly demand by admission type

Summarize local starts by hour and reservation linkage. Local hour is based on initiation time and includes failures.

Tables used include charging_sessions. The query returned 36 rows. The sum:sessions check reconciled observed 100000 with expected 100000. [SQL](analytics/VG07-19.sql) [Complete result](evidence/outputs/VG07-19.tsv)

| local_hour | admission | sessions |
| --- | --- | --- |
| 5 | booked | 68 |
| 5 | walk_in | 172 |
| 6 | booked | 1019 |

### VG07-20 Busiest stations within each region

Rank stations by initiated sessions, including possible tied ranks. Show up to five distinct ranks per region.

Tables used include charging_ports, charging_sessions, stations. The query returned 25 rows. The independent grouped source totals and Python threshold/rank check reconciled observed 25 with expected 25. [SQL](analytics/VG07-20.sql) [Complete result](evidence/outputs/VG07-20.tsv)

| region_id | station_code | sessions | demand_rank |
| --- | --- | --- | --- |
| 1 | SIM_S079 | 1058 | 1 |
| 1 | SIM_S075 | 1012 | 2 |
| 1 | SIM_S071 | 1001 | 3 |

## Energy

### VG07-21 Billed energy by region and calendar month

Measure billed energy for a July local initiation cohort and show a cross-region result suitable for range-index benchmarking.

Tables used include charging_ports, charging_sessions, regions, session_charges, stations. The query returned 5 rows. The sum:billed_kwh check reconciled observed 155106.954 with expected 155106.954. [SQL](analytics/VG07-21.sql) [Complete result](evidence/outputs/VG07-21.tsv)

| region_code | issued_charges | billed_kwh |
| --- | --- | --- |
| BEI | 1830 | 35089.615 |
| HAN | 1027 | 19254.460 |
| NAN | 1173 | 22473.939 |

### VG07-22 Session meter evidence for a daily cohort

Summarize meter volume and precision by segment for a fixed local date. This avoids subtracting cumulative readings across meter resets.

Tables used include charging_sessions, session_energy_records. The query returned 270 rows. The sum:readings check reconciled observed 1058 with expected 1058. [SQL](analytics/VG07-22.sql) [Complete result](evidence/outputs/VG07-22.tsv)

| session_id | segment_no | readings | first_kwh | final_kwh |
| --- | --- | --- | --- | --- |
| 750 | 1 | 4 | 9564.000 | 9566.735 |
| 1167 | 1 | 3 | 12926.000 | 12938.283 |
| 1252 | 1 | 3 | 12352.000 | 12356.070 |

### VG07-23 Gross annual charging utilization

Compare occupied hours with all provisioned port-hours in the fixed synthetic year. The denominator does not subtract downtime. Clip occupancy to the year.

Tables used include charging_ports, charging_sessions, stations. The query returned 5 rows. The sum:port_count check reconciled observed 1000 with expected 1000. [SQL](analytics/VG07-23.sql) [Complete result](evidence/outputs/VG07-23.tsv)

| region_id | port_count | occupied_hours | utilization_pct |
| --- | --- | --- | --- |
| 1 | 268 | 19105.97 | 0.814 |
| 2 | 232 | 15288.27 | 0.752 |
| 3 | 200 | 13636.53 | 0.778 |

### VG07-24 Latest assessment disposition

Use row numbers to separate current assessment state from superseded revisions. Sum accepted energy only on latest accepted evidence.

Tables used include session_energy_assessments. The query returned 2 rows. The sum:sessions check reconciled observed 98028 with expected 98028. [SQL](analytics/VG07-24.sql) [Complete result](evidence/outputs/VG07-24.tsv)

| validation_state | sessions | accepted_kwh |
| --- | --- | --- |
| accepted | 96077 | 1826776.039 |
| under_review | 1951 | 0.000 |

### VG07-25 Meter anomaly workload

Group review type, materiality and disposition, separating expected synthetic anomalies from measured energy.

Tables used include metering_anomalies. The query returned 4 rows. The sum:anomalies check reconciled observed 3919 with expected 3919. [SQL](analytics/VG07-25.sql) [Complete result](evidence/outputs/VG07-25.tsv)

| kind | material | disposition | anomalies |
| --- | --- | --- | --- |
| duplicate_conflict | 1 | reconciled | 985 |
| late_reading | 1 | reconciled | 983 |
| missing_interior | 1 | open | 973 |

## Finance

### VG07-26 Issued revenue by region and tariff family

Sum issued CNY and kWh by region and tariff connector for the first local quarter. Receipt timing is handled separately.

Tables used include charging_ports, charging_sessions, regions, session_charges, stations, tariff_versions, tariffs. The query returned 15 rows. The sum:issued_cny check reconciled observed 442925.79 with expected 442925.79. [SQL](analytics/VG07-26.sql) [Complete result](evidence/outputs/VG07-26.tsv)

| region_code | connector_type_id | charges | billed_kwh | issued_cny |
| --- | --- | --- | --- | --- |
| BEI | 1 | 1794 | 8396.273 | 5206.03 |
| BEI | 2 | 1699 | 45318.256 | 40334.05 |
| BEI | 3 | 1937 | 50266.956 | 58310.43 |

### VG07-27 Capture attempts and posted amounts

Compare received payment outcomes by method. Use a separate succeeded-only cash field to avoid interpreting attempted amounts as cash.

Tables used include payment_methods, payments. The query returned 9 rows. The sum:captured_cny check reconciled observed 1826849.36 with expected 1826849.36. [SQL](analytics/VG07-27.sql) [Complete result](evidence/outputs/VG07-27.tsv)

| method_code | payment_state | attempts | attempted_cny | captured_cny |
| --- | --- | --- | --- | --- |
| INVOICE | failed | 776 | 15340.52 | 0.00 |
| INVOICE | reconciliation_required | 161 | 3411.79 | 0.00 |
| INVOICE | succeeded | 6218 | 128435.37 | 128435.37 |

### VG07-28 Regional payment and refund reconciliation

Pre-aggregate successful refunds by payment to avoid multiplying captures, then report receipts, refunds and net cash for Q3 captures.

Tables used include charging_ports, charging_sessions, payments, refunds, regions, stations. The query returned 5 rows. The sum:net_cny check reconciled observed 487494.73 with expected 487494.73. [SQL](analytics/VG07-28.sql) [Complete result](evidence/outputs/VG07-28.tsv)

| region_code | captures | captured_cny | refunded_cny | net_cny |
| --- | --- | --- | --- | --- |
| BEI | 5194 | 112564.49 | 1082.39 | 111482.10 |
| HAN | 2905 | 62912.52 | 508.89 | 62403.63 |
| NAN | 3402 | 72101.93 | 683.70 | 71418.23 |

### VG07-29 Uncaptured issued charges by month

Use an anti-existence check to quantify issued obligations without successful capture. This combines unpaid and unresolved cases without assuming collection.

Tables used include payments, session_charges. The query returned 12 rows. The sum:uncaptured_cny check reconciled observed 110382.06 with expected 110382.06. [SQL](analytics/VG07-29.sql) [Complete result](evidence/outputs/VG07-29.tsv)

| local_month | uncaptured_charges | uncaptured_cny |
| --- | --- | --- |
| 2025-01 | 473 | 8523.56 |
| 2025-02 | 413 | 7805.77 |
| 2025-03 | 439 | 7815.70 |

### VG07-30 Monthly cash and running net receipts

Combine cash settlements and refunds with UNION ALL. Apply a running total across actual local resolution months.

Tables used include payments, refunds. The query returned 13 rows. The last:running_net_cny check reconciled observed 1805320.14 with expected 1805320.14. [SQL](analytics/VG07-30.sql) [Complete result](evidence/outputs/VG07-30.tsv)

| local_month | net_cny | running_net_cny |
| --- | --- | --- |
| 2025-01 | 138031.74 | 138031.74 |
| 2025-02 | 130570.68 | 268602.42 |
| 2025-03 | 142194.69 | 410797.11 |

## Service

### VG07-31 Fault severity and clearing time

Report by regional severity and distinguish complete clearance durations from unresolved fault counts.

Tables used include charging_ports, fault_events, stations. The query returned 10 rows. The sum:faults check reconciled observed 4541 with expected 4541. [SQL](analytics/VG07-31.sql) [Complete result](evidence/outputs/VG07-31.tsv)

| region_id | detected_class | faults | unresolved | mean_clear_minutes |
| --- | --- | --- | --- | --- |
| 1 | blocking | 450 | 0 | 30.06 |
| 1 | critical | 781 | 0 | 12.00 |
| 2 | blocking | 383 | 0 | 30.06 |

### VG07-32 Technician maintenance workload

Show assigned and completed workload by technician home region. A left join retains every technician.

Tables used include maintenance_tasks, technicians. The query returned 100 rows. The sum:tasks check reconciled observed 5000 with expected 5000. [SQL](analytics/VG07-32.sql) [Complete result](evidence/outputs/VG07-32.tsv)

| home_region_id | technician_code | tasks | completed | work_seconds |
| --- | --- | --- | --- | --- |
| 1 | SIM_T001 | 50 | 49 | 67020 |
| 1 | SIM_T002 | 50 | 49 | 67620 |
| 1 | SIM_T003 | 50 | 48 | 66660 |

### VG07-33 Maintenance schedule adherence

Compare task outcomes and average start slippage for preventive and corrective work.

Tables used include maintenance_tasks. The query returned 3 rows. The sum:tasks check reconciled observed 5000 with expected 5000. [SQL](analytics/VG07-33.sql) [Complete result](evidence/outputs/VG07-33.tsv)

| task_kind | task_state | tasks | mean_start_delay_minutes |
| --- | --- | --- | --- |
| corrective | completed | 1666 | 2.00 |
| preventive | canceled | 115 | NULL |
| preventive | completed | 3219 | 2.00 |

### VG07-34 June fault-to-maintenance response

Report June detected faults by region and severity with linked task counts. Pre-aggregate the task link if a fault has multiple tasks.

Tables used include charging_ports, fault_events, maintenance_tasks, stations. The query returned 10 rows. The sum:faults check reconciled observed 390 with expected 390. [SQL](analytics/VG07-34.sql) [Complete result](evidence/outputs/VG07-34.tsv)

| region_id | detected_class | faults | linked_tasks | mean_response_minutes |
| --- | --- | --- | --- | --- |
| 1 | blocking | 36 | 36 | 2.00 |
| 1 | critical | 63 | 0 | NULL |
| 2 | blocking | 29 | 29 | 2.00 |

### VG07-35 Stations with recurring critical faults

List stations with five or more critical faults, using HAVING after grouping.

Tables used include charging_ports, fault_events, stations. The query returned 229 rows. The independent grouped source totals and Python threshold/rank check reconciled observed 229 with expected 229. [SQL](analytics/VG07-35.sql) [Complete result](evidence/outputs/VG07-35.tsv)

| station_code | critical_faults |
| --- | --- |
| SIM_S143 | 39 |
| SIM_S207 | 37 |
| SIM_S071 | 34 |

## Operations

### VG07-36 Month-over-month session change

Aggregate local monthly initiations, then use LAG for prior volumes and percentage change.

Tables used include charging_sessions. The query returned 12 rows. The sum:sessions check reconciled observed 100000 with expected 100000. [SQL](analytics/VG07-36.sql) [Complete result](evidence/outputs/VG07-36.tsv)

| local_month | sessions | previous_sessions | change_count | change_pct |
| --- | --- | --- | --- | --- |
| 2025-01 | 8384 | NULL | NULL | NULL |
| 2025-02 | 7768 | 8384 | -616 | -7.35 |
| 2025-03 | 8528 | 7768 | 760 | 9.78 |

### VG07-37 Charging-to-cash outcome funnel

Build distinct session sets per stage and report pipeline counts from initiations through successful capture.

Tables used include charging_sessions, payments, session_charges. The query returned 1 rows. The metric:succeeded check reconciled observed 89669 with expected 89669. [SQL](analytics/VG07-37.sql) [Complete result](evidence/outputs/VG07-37.tsv)

| initiated | started | charged | succeeded |
| --- | --- | --- | --- |
| 100000 | 98028 | 95106 | 89669 |

### VG07-38 Receipt correlation by event category

Cross-check namespaced receipts against historical audit records and categorize each matching outcome.

Tables used include audit_logs, operation_requests. The query returned 13 rows. The sum:audit_events check reconciled observed 901565 with expected 901565. [SQL](analytics/VG07-38.sql) [Complete result](evidence/outputs/VG07-38.tsv)

| target_type | audit_events | linked_receipts |
| --- | --- | --- |
| ASSESSMENT | 99011 | 99011 |
| CHARGE | 95106 | 95106 |
| FAULT | 9082 | 9082 |

### VG07-39 Stations above regional mean volume

Use a correlated subquery over station aggregates to compare sites with their own regional mean demand.

Tables used include charging_ports, charging_sessions, stations. The query returned 119 rows. The independent grouped source totals and Python threshold/rank check reconciled observed 119 with expected 119. [SQL](analytics/VG07-39.sql) [Complete result](evidence/outputs/VG07-39.tsv)

| region_id | station_code | sessions |
| --- | --- | --- |
| 1 | SIM_S079 | 1058 |
| 1 | SIM_S075 | 1012 |
| 1 | SIM_S071 | 1001 |

### VG07-40 Settlement backlog and synthetic anomalies

Summarize latest open assessments by age from a fixed UTC cutoff date and identify those with material anomaly evidence.

Tables used include charging_sessions, metering_anomalies, session_energy_assessments. The query returned 2 rows. The sum:open_sessions check reconciled observed 1951 with expected 1951. [SQL](analytics/VG07-40.sql) [Complete result](evidence/outputs/VG07-40.tsv)

| age_cohort | open_sessions | material_anomaly |
| --- | --- | --- |
| December cohort | 170 | 170 |
| Earlier cohort | 1781 | 1781 |
