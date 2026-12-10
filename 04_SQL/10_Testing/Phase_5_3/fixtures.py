"""Deterministic, transaction-only VoltGrid integrity fixtures."""

from decimal import Decimal


BASE_ID = 4053000000
PRIOR = "2030-01-01 00:00:00.000000"
START = "2030-01-02 10:00:00.000000"
STARTED = "2030-01-02 10:00:01.000000"
END = "2030-01-02 10:30:00.000000"
AFTER = "2030-01-02 10:31:00.000000"
LATER = "2030-01-02 11:00:00.000000"
FUTURE = "2030-02-01 00:00:00.000000"


def fixture_rows():
    # Referenced values are repeated explicitly so the test evidence is reproducible.
    region, operator, connector, user, model, method = (BASE_ID + n for n in range(1, 7))
    station, vehicle, tariff, technician, port, ownership, version = (
        BASE_ID + n for n in range(10, 17)
    )
    reservation, fault, session, payment = (BASE_ID + n for n in range(20, 24))
    return {
        "regions": dict(region_id=region, region_code="P53_REGION", name="P53 region"),
        "operators": dict(operator_id=operator, operator_code="P53_OPERATOR", name="P53 operator"),
        "connector_types": dict(connector_type_id=connector, connector_code="P53_TYPE",
                                mode="ac", name="P53 connector"),
        "users": dict(user_id=user, user_code="P53_USER", display_name="P53 customer",
                      eligibility="active", registered_at=PRIOR),
        "vehicle_models": dict(model_id=model, model_code="P53_MODEL", name="P53 model",
                               capacity_kwh=Decimal("50.000")),
        "payment_methods": dict(method_id=method, method_code="P53_METHOD", name="P53 payment", enabled=1),
        "audit_logs": dict(audit_id=BASE_ID+30, actor_type="system", actor_ref=b"P53_ACTOR",
                           actor_label="P53 system", target_type="P53_TEST", target_ref=b"P53_TARGET",
                           action_code="P53_VERIFY", event_at=START, recorded_at=AFTER,
                           correlation_key=b"P53_CORRELATION", detail="P53 fixture"),
        "operation_requests": dict(operation_code="P53_VERIFY", request_key=b"P53_REQUEST",
                                   input_digest=b"P"*32, result_code="P53_OK", result_ref=b"P53_RESULT",
                                   decided_at=AFTER),
        "stations": dict(station_id=station, station_code="P53_STATION", region_id=region,
                         operator_id=operator, name="P53 station", location_label="P53 site",
                         commissioned_at=PRIOR),
        "vehicle_model_connectors": dict(model_id=model, connector_type_id=connector, limit_kw=Decimal("22")),
        "vehicles": dict(vehicle_id=vehicle, vehicle_code="P53_VEHICLE", model_id=model, registered_at=PRIOR),
        "tariffs": dict(tariff_id=tariff, operator_id=operator, connector_type_id=connector, name="P53 tariff"),
        "technicians": dict(technician_id=technician, technician_code="P53_TECH",
                            home_region_id=region, display_name="P53 technician", active=1),
        "charging_ports": dict(port_id=port, station_id=station, port_code="P53_PORT",
                               connector_type_id=connector, rated_kw=Decimal("22"), commissioned_at=PRIOR),
        "station_status_history": dict(station_id=station, effective_from=PRIOR, effective_to=FUTURE,
                                       admin_state="in_service", reason="P53 station history"),
        "vehicle_ownerships": dict(ownership_id=ownership, vehicle_id=vehicle, user_id=user,
                                   valid_from=PRIOR, valid_to=FUTURE),
        "tariff_versions": dict(tariff_version_id=version, tariff_id=tariff, effective_from=PRIOR,
                                effective_to=FUTURE, published_at=PRIOR, rate_cny_per_kwh=Decimal("1.0000")),
        "port_status_history": dict(port_id=port, effective_from=PRIOR, effective_to=FUTURE,
                                    admin_state="in_service", reason="P53 port history"),
        "reservations": dict(reservation_id=reservation, port_id=port, ownership_id=ownership,
                             requested_at=PRIOR, booked_from=START, booked_until=END,
                             booking_state="fulfilled", closed_at=STARTED, close_reason="P53 charged"),
        "fault_events": dict(fault_id=fault, station_id=station, port_id=None, occurred_at=END,
                             detected_at=END, detected_class="critical", fault_state="cleared",
                             cleared_at=AFTER, description="P53 fault"),
        "maintenance_tasks": dict(task_id=BASE_ID+31, station_id=station, port_id=None,
                                  technician_id=technician, fault_id=fault, task_kind="corrective",
                                  task_state="completed", planned_from=END, planned_until=LATER,
                                  started_at=END, ended_at=AFTER, outcome="P53 completed"),
        "fault_blocks": dict(fault_id=fault, block_from=END, block_until=AFTER, block_kind="critical"),
        "charging_sessions": dict(session_id=session, port_id=port, ownership_id=ownership,
                                  reservation_id=reservation, tariff_version_id=version, primary_fault_id=None,
                                  session_state="completed", initiated_at=START, started_at=STARTED,
                                  terminal_at=END, authorized_until=END, meter_identity=b"P53_METER",
                                  end_reason="P53 completion"),
        "meter_segments": dict(session_id=session, segment_no=1, effective_from=STARTED, evidence_ref=b"P53_RESET"),
        "session_energy_assessments": dict(session_id=session, revision=201, validation_state="accepted",
                                           evidence_cutoff=END, accepted_kwh=Decimal("1.005"),
                                           reviewed_at=AFTER, reviewer_ref=b"P53_REVIEWER", method_code="P53_METER"),
        "session_energy_records": dict(session_id=session, reading_no=101, event_token=b"P53_READING",
                                       segment_no=1, observed_meter=b"P53_METER", observed_at=END,
                                       received_at=END, cumulative_kwh=Decimal("1.005")),
        "session_charges": dict(session_id=session, assessment_revision=201, billed_kwh=Decimal("1.005"),
                                applied_rate=Decimal("1.0000"), rounding_code="HALF_UP_2",
                                amount_cny=Decimal("1.01"), issued_at=AFTER),
        "metering_anomalies": dict(session_id=session, anomaly_no=301, reading_no=101, kind="missing_start",
                                   material=0, expected_at=STARTED, detected_at=END,
                                   disposition="accepted_evidence", evidence="P53 reviewed"),
        "assessment_readings": dict(session_id=session, revision=201, reading_no=101, role="end"),
        "payments": dict(payment_id=payment, charge_session_id=session, method_id=method,
                         attempt_key=b"P53_ATTEMPT", requested_amount=Decimal("1.01"),
                         payment_state="succeeded", requested_at=AFTER, resolved_at=AFTER, outcome_code="P53_OK"),
        "assessment_anomalies": dict(session_id=session, revision=201, anomaly_no=301,
                                    disposition_snapshot="accepted_evidence", material_snapshot=0),
        "refunds": dict(refund_id=BASE_ID+32, payment_id=payment, refund_key=b"P53_REFUND",
                        amount_cny=Decimal("0.01"), refund_state="succeeded", requested_at=AFTER,
                        resolved_at=AFTER, reason="P53 refund"),
    }
