"""Read-only business, integrity and distribution queries for generated data."""


def overlap(name, grouping, table, fields, where):
    start, end = fields
    return name, f"""SELECT COUNT(*) FROM (
        SELECT {start} AS starts, MAX({end}) OVER (
          PARTITION BY {grouping} ORDER BY {start}, {end}
          ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS prior_end
        FROM {table} WHERE {where}
    ) AS intervals WHERE prior_end>starts"""


def checks(schema):
    for table, spec in schema.items():
        for fk in spec.foreign:
            pairing = " AND ".join(f"p.`{p}`=c.`{c}`" for c,p in zip(fk.columns,fk.parent_columns,strict=True))
            nonnull = " AND ".join(f"c.`{c}` IS NOT NULL" for c in fk.columns)
            yield fk.name, (f"SELECT COUNT(*) FROM `{table}` c LEFT JOIN `{fk.parent}` p ON {pairing} "
                            f"WHERE {nonnull} AND p.`{fk.parent_columns[0]}` IS NULL")
    yield overlap("ownership_overlap","vehicle_id","vehicle_ownerships",
                  ("valid_from","COALESCE(valid_to,'9999-01-01')"),"TRUE")
    yield overlap("tariff_overlap","tariff_id","tariff_versions",
                  ("effective_from","COALESCE(effective_to,'9999-01-01')"),"TRUE")
    for subject in ("station","port"):
        yield overlap(f"{subject}_history_overlap",f"{subject}_id",f"{subject}_status_history",
                      ("effective_from","COALESCE(effective_to,'9999-01-01')"),"TRUE")
    yield overlap("session_port_overlap","port_id","charging_sessions",("initiated_at","terminal_at"),"TRUE")
    yield overlap("session_vehicle_overlap","o.vehicle_id",
                  "charging_sessions s JOIN vehicle_ownerships o USING(ownership_id)",("initiated_at","terminal_at"),"TRUE")
    yield overlap("booking_port_overlap","port_id","reservations",("booked_from","booked_until"),
                  "booking_state IN('fulfilled','expired','confirmed')")
    yield overlap("booking_vehicle_overlap","o.vehicle_id","reservations r JOIN vehicle_ownerships o USING(ownership_id)",
                  ("booked_from","booked_until"),"booking_state IN('fulfilled','expired','confirmed')")
    yield overlap("technician_work_overlap","technician_id","maintenance_tasks",("started_at","ended_at"),
                  "task_state='completed'")
    yield "one_current_owner", """SELECT COUNT(*) FROM vehicles v
        LEFT JOIN (SELECT vehicle_id,COUNT(*) n FROM vehicle_ownerships WHERE valid_to IS NULL GROUP BY vehicle_id) o
          ON o.vehicle_id=v.vehicle_id WHERE COALESCE(o.n,0)<>1"""
    yield "ownership_gap", """SELECT COUNT(*) FROM (SELECT o.*,v.registered_at,
        ROW_NUMBER() OVER(PARTITION BY vehicle_id ORDER BY valid_from) AS seq,
        LAG(valid_to) OVER(PARTITION BY vehicle_id ORDER BY valid_from) AS previous_end
        FROM vehicle_ownerships o JOIN vehicles v USING(vehicle_id)) x
        WHERE (seq=1 AND valid_from<>registered_at) OR (seq>1 AND NOT(valid_from<=>previous_end))"""
    yield "session_owner_time", """SELECT COUNT(*) FROM charging_sessions s JOIN vehicle_ownerships o USING(ownership_id)
        JOIN users u USING(user_id) WHERE s.initiated_at<o.valid_from OR
        (o.valid_to IS NOT NULL AND s.terminal_at>o.valid_to) OR u.registered_at>s.initiated_at OR u.eligibility<>'active'"""
    yield "booking_owner_time", """SELECT COUNT(*) FROM reservations r JOIN vehicle_ownerships o USING(ownership_id)
        WHERE r.requested_at<o.valid_from OR (o.valid_to IS NOT NULL AND r.booked_until>o.valid_to)
        OR (r.booking_state='expired' AND r.closed_at<>r.booked_from+INTERVAL 15 MINUTE)
        OR (r.booking_state='canceled' AND r.closed_at>r.booked_from)"""
    yield "booking_session_link", """SELECT COUNT(*) FROM reservations r
        LEFT JOIN charging_sessions s USING(reservation_id) WHERE
        (r.booking_state='fulfilled')<>(s.session_id IS NOT NULL) OR
        (s.session_id IS NOT NULL AND (r.port_id<>s.port_id OR r.ownership_id<>s.ownership_id OR
         s.started_at<r.booked_from OR s.started_at>=r.booked_from+INTERVAL 15 MINUTE OR
         s.terminal_at>r.booked_until OR r.closed_at<>s.started_at))"""
    yield "walkin_cap_and_buffer", """SELECT COUNT(*) FROM charging_sessions s
        WHERE s.started_at IS NOT NULL AND s.reservation_id IS NULL AND (
          s.authorized_until>s.started_at+INTERVAL 60 MINUTE OR EXISTS (
          SELECT 1 FROM reservations r WHERE r.port_id=s.port_id AND r.booking_state IN('fulfilled','expired','confirmed')
          AND r.booked_from>s.started_at AND r.booked_from<s.authorized_until+INTERVAL 10 MINUTE))"""
    for name, child in (("session","charging_sessions"),("reservation","reservations")):
        yield f"{name}_connector", f"""SELECT COUNT(*) FROM {child} s JOIN charging_ports p USING(port_id)
            JOIN vehicle_ownerships o USING(ownership_id) JOIN vehicles v USING(vehicle_id)
            WHERE NOT EXISTS (SELECT 1 FROM vehicle_model_connectors c
            WHERE c.model_id=v.model_id AND c.connector_type_id=p.connector_type_id)"""
    yield "inactive_during_session", """SELECT COUNT(*) FROM charging_sessions s JOIN charging_ports p USING(port_id)
        WHERE NOT EXISTS (SELECT 1 FROM port_status_history h WHERE h.port_id=s.port_id AND h.admin_state='in_service'
             AND h.effective_from<=s.initiated_at AND (h.effective_to IS NULL OR h.effective_to>=s.terminal_at))
        OR NOT EXISTS (SELECT 1 FROM station_status_history h WHERE h.station_id=p.station_id AND h.admin_state='in_service'
             AND h.effective_from<=s.initiated_at AND (h.effective_to IS NULL OR h.effective_to>=s.terminal_at))"""
    yield "tariff_binding", """SELECT COUNT(*) FROM charging_sessions s JOIN tariff_versions v USING(tariff_version_id)
        JOIN tariffs t USING(tariff_id) JOIN charging_ports p USING(port_id) JOIN stations st USING(station_id)
        WHERE t.operator_id<>st.operator_id OR t.connector_type_id<>p.connector_type_id OR v.published_at>s.started_at
         OR s.started_at<v.effective_from OR (v.effective_to IS NOT NULL AND s.started_at>=v.effective_to)"""
    yield "primary_fault_scope", """SELECT COUNT(*) FROM charging_sessions s LEFT JOIN fault_events f ON f.fault_id=s.primary_fault_id
        WHERE s.session_state='interrupted' AND (f.fault_id IS NULL OR f.port_id<>s.port_id
        OR f.detected_class<>'critical' OR f.detected_at<>s.terminal_at)"""
    yield "fault_during_session", """SELECT COUNT(*) FROM fault_events f JOIN fault_blocks b USING(fault_id)
        JOIN charging_sessions s ON s.port_id=f.port_id
        WHERE s.initiated_at<COALESCE(b.block_until,'9999-01-01') AND s.terminal_at>b.block_from"""
    yield "fault_timestamps", """SELECT COUNT(*) FROM fault_events f LEFT JOIN fault_blocks b USING(fault_id)
        WHERE f.occurred_at>f.detected_at OR (b.fault_id IS NOT NULL AND
              (b.block_from<f.detected_at OR NOT(b.block_until<=>f.cleared_at)))"""
    yield "maintenance_scope_time", """SELECT COUNT(*) FROM maintenance_tasks m JOIN charging_ports p ON p.port_id=m.port_id
        JOIN stations s ON s.station_id=p.station_id JOIN technicians t ON t.technician_id=m.technician_id
        LEFT JOIN fault_events f ON f.fault_id=m.fault_id
        WHERE t.home_region_id<>s.region_id OR (m.task_state='completed' AND
          (m.started_at<m.planned_from OR m.ended_at>m.planned_until)) OR
          (m.task_kind='corrective' AND (f.port_id<>m.port_id OR f.detected_at>m.started_at OR f.cleared_at<m.ended_at))"""
    yield "maintenance_during_session", """SELECT COUNT(*) FROM maintenance_tasks m JOIN charging_sessions s USING(port_id)
        WHERE m.task_state='completed' AND s.initiated_at<m.planned_until AND s.terminal_at>m.planned_from"""
    yield "meter_bounds", """SELECT COUNT(*) FROM session_energy_records m JOIN charging_sessions s USING(session_id)
        JOIN meter_segments g USING(session_id,segment_no)
        WHERE s.started_at IS NULL OR m.observed_meter<>s.meter_identity OR m.observed_at<s.started_at
          OR m.observed_at>s.terminal_at OR m.received_at<m.observed_at OR m.observed_at<g.effective_from
          OR (m.observed_at<>s.terminal_at AND
           LEAST(MOD(TIMESTAMPDIFF(SECOND,s.started_at,m.observed_at),900),
            900-MOD(TIMESTAMPDIFF(SECOND,s.started_at,m.observed_at),900))>60)"""
    yield "meter_boundaries", """SELECT COUNT(*) FROM charging_sessions s LEFT JOIN (
        SELECT session_id,MIN(observed_at) first_observed,MAX(observed_at) last_observed,COUNT(*) readings
        FROM session_energy_records GROUP BY session_id) m USING(session_id)
        WHERE (s.started_at IS NULL AND m.readings IS NOT NULL) OR (s.started_at IS NOT NULL
         AND (m.readings IS NULL OR m.readings<2 OR m.first_observed<>s.started_at OR m.last_observed<>s.terminal_at))"""
    yield "meter_power_and_monotonicity", """SELECT COUNT(*) FROM (
        SELECT m.*,p.rated_kw,LAG(m.cumulative_kwh) OVER w AS previous_kwh,LAG(m.observed_at) OVER w AS previous_at
        FROM session_energy_records m JOIN charging_sessions s USING(session_id) JOIN charging_ports p USING(port_id)
        WINDOW w AS (PARTITION BY m.session_id,m.segment_no ORDER BY m.observed_at,m.reading_no)
        ) t WHERE previous_at IS NOT NULL AND (observed_at<=previous_at OR cumulative_kwh<previous_kwh
         OR cumulative_kwh-previous_kwh>1.05*rated_kw*TIMESTAMPDIFF(SECOND,previous_at,observed_at)/3600+0.002)"""
    yield "assessment_matching_evidence", """SELECT COUNT(*) FROM session_energy_assessments a
        JOIN charging_sessions s USING(session_id) LEFT JOIN (
        SELECT ar.session_id,ar.revision,COUNT(*) n,SUM(ar.role='start') starts,SUM(ar.role='end') ends,
          MAX(CASE WHEN ar.role='end' THEN m.cumulative_kwh END)-
          MAX(CASE WHEN ar.role='start' THEN m.cumulative_kwh END) derived,MAX(m.received_at) receipt
        FROM assessment_readings ar JOIN session_energy_records m USING(session_id,reading_no)
        GROUP BY ar.session_id,ar.revision) v USING(session_id,revision)
        WHERE a.validation_state='accepted' AND (v.n IS NULL OR v.starts<>1 OR v.ends<>1
         OR NOT(v.derived<=>a.accepted_kwh) OR a.evidence_cutoff<v.receipt OR a.reviewed_at<a.evidence_cutoff
         OR (a.evidence_cutoff>=s.terminal_at+INTERVAL 24 HOUR AND a.method_code<>'MANUAL_EVIDENCE'))"""
    yield "assessment_anomaly_snapshot", """SELECT COUNT(*) FROM assessment_anomalies a
        JOIN metering_anomalies m USING(session_id,anomaly_no)
        WHERE a.material_snapshot<>m.material OR a.disposition_snapshot<>m.disposition"""
    yield "charge_integrity", """SELECT COUNT(*) FROM session_charges c
        JOIN session_energy_assessments a ON a.session_id=c.session_id AND a.revision=c.assessment_revision
        JOIN charging_sessions s ON s.session_id=c.session_id JOIN tariff_versions v USING(tariff_version_id)
        WHERE a.validation_state<>'accepted' OR a.accepted_kwh<>c.billed_kwh OR c.issued_at<a.reviewed_at
          OR c.applied_rate<>v.rate_cny_per_kwh OR c.amount_cny<>ROUND(c.billed_kwh*c.applied_rate,2)"""
    yield "capture_amount_and_time", """SELECT COUNT(*) FROM payments p JOIN session_charges c ON c.session_id=p.charge_session_id
        WHERE p.requested_amount<>c.amount_cny OR p.requested_at<c.issued_at OR
        (p.resolved_at IS NOT NULL AND p.resolved_at<p.requested_at)"""
    yield "capture_duplicates", """SELECT COUNT(*) FROM (SELECT charge_session_id FROM payments
        WHERE payment_state IN('succeeded','pending','reconciliation_required') GROUP BY charge_session_id HAVING COUNT(*)>1) d"""
    yield "payment_attempt_overlap", """SELECT COUNT(*) FROM (SELECT p.*,LEAD(requested_at) OVER
        (PARTITION BY charge_session_id ORDER BY requested_at,payment_id) AS next_attempt FROM payments p) x
        WHERE next_attempt IS NOT NULL AND (resolved_at IS NULL OR resolved_at>next_attempt OR payment_state='succeeded')"""
    yield "refund_capture_time", """SELECT COUNT(*) FROM refunds r JOIN payments p USING(payment_id)
        WHERE p.payment_state<>'succeeded' OR r.requested_at<p.resolved_at"""
    yield "refund_headroom", """SELECT COUNT(*) FROM (SELECT p.payment_id FROM refunds r JOIN payments p USING(payment_id)
        GROUP BY p.payment_id,p.requested_amount HAVING SUM(IF(r.refund_state IN('pending','succeeded'),r.amount_cny,0))>p.requested_amount) v"""
    yield "meter_token_duplicates", """SELECT COUNT(*) FROM (SELECT session_id,event_token FROM session_energy_records
        GROUP BY session_id,event_token HAVING COUNT(*)>1) d"""
    yield "audit_correlation", """SELECT COUNT(*) FROM audit_logs a LEFT JOIN operation_requests o
        ON o.operation_code=CONCAT('SIM_',a.action_code) AND o.request_key=a.correlation_key
        WHERE o.request_key IS NULL OR o.decided_at<>a.event_at OR a.recorded_at<a.event_at"""


def distributions():
    return {
        "regions": """SELECT r.region_code,COUNT(DISTINCT st.station_id),COUNT(DISTINCT p.port_id),
                         COUNT(DISTINCT s.session_id)
          FROM regions r JOIN stations st USING(region_id) JOIN charging_ports p USING(station_id)
          LEFT JOIN charging_sessions s USING(port_id) GROUP BY r.region_code ORDER BY r.region_code""",
        "station_classes": """SELECT region_code,ports,COUNT(*) FROM (
          SELECT r.region_code,s.station_id,COUNT(*) ports FROM regions r JOIN stations s USING(region_id)
          JOIN charging_ports p USING(station_id) GROUP BY r.region_code,s.station_id) g
          GROUP BY region_code,ports ORDER BY region_code,ports""",
        "users": "SELECT eligibility,COUNT(*) FROM users GROUP BY eligibility ORDER BY eligibility",
        "technicians": "SELECT region_code,COUNT(*) FROM technicians t JOIN regions r ON r.region_id=t.home_region_id GROUP BY region_code ORDER BY region_code",
        "session_state": "SELECT session_state,COUNT(*) FROM charging_sessions GROUP BY session_state ORDER BY session_state",
        "local_hour_by_region": """SELECT r.region_code,HOUR(s.initiated_at+INTERVAL 8 HOUR),COUNT(*)
          FROM charging_sessions s JOIN charging_ports p USING(port_id) JOIN stations st USING(station_id)
          JOIN regions r USING(region_id) GROUP BY 1,2 ORDER BY 1,2""",
        "session_duration": """SELECT CASE WHEN TIMESTAMPDIFF(MINUTE,started_at,terminal_at)<30 THEN 'LT30'
          WHEN TIMESTAMPDIFF(MINUTE,started_at,terminal_at)<45 THEN '30_TO_44'
          ELSE '45_TO_60' END bucket,COUNT(*) FROM charging_sessions WHERE started_at IS NOT NULL GROUP BY bucket ORDER BY bucket""",
        "reservation_state": "SELECT booking_state,COUNT(*) FROM reservations GROUP BY booking_state ORDER BY booking_state",
        "assessments": "SELECT validation_state,COUNT(*) FROM session_energy_assessments GROUP BY validation_state ORDER BY validation_state",
        "payments": "SELECT payment_state,COUNT(*),SUM(requested_amount) FROM payments GROUP BY payment_state ORDER BY payment_state",
        "refunds": "SELECT refund_state,COUNT(*),SUM(amount_cny) FROM refunds GROUP BY refund_state ORDER BY refund_state",
        "anomalies": "SELECT kind,disposition,COUNT(*) FROM metering_anomalies GROUP BY kind,disposition ORDER BY kind,disposition",
        "faults": "SELECT detected_class,COUNT(*) FROM fault_events GROUP BY detected_class ORDER BY detected_class",
        "maintenance": "SELECT task_kind,task_state,COUNT(*) FROM maintenance_tasks GROUP BY task_kind,task_state ORDER BY task_kind,task_state",
        "billing_and_metering": "SELECT SUM(billed_kwh),SUM(amount_cny) FROM session_charges",
        "successful_cash": """SELECT COALESCE((SELECT SUM(requested_amount) FROM payments WHERE payment_state='succeeded'),0),
          COALESCE((SELECT SUM(amount_cny) FROM refunds WHERE refund_state='succeeded'),0)"""
    }
