-- Direct privileges of the locked object owner only. No schema-wide DML, DELETE,
-- account privileges, grant option, or base-table access for any login role.
-- UPDATE on the guard-only master tables enables existing SELECT ... FOR UPDATE.
GRANT INSERT ON voltgrid.assessment_anomalies TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT ON voltgrid.assessment_readings TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, TRIGGER ON voltgrid.audit_logs TO 'vg55_owner'@'localhost';
GRANT SELECT, UPDATE ON voltgrid.charging_ports TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.charging_sessions TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.fault_blocks TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.fault_events TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.maintenance_tasks TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT ON voltgrid.meter_segments TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.metering_anomalies TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE, TRIGGER ON voltgrid.operation_requests TO 'vg55_owner'@'localhost';
GRANT SELECT ON voltgrid.payment_methods TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.payments TO 'vg55_owner'@'localhost';
GRANT SELECT ON voltgrid.port_status_history TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.refunds TO 'vg55_owner'@'localhost';
GRANT SELECT ON voltgrid.regions TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.reservations TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE, TRIGGER ON voltgrid.session_charges TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.session_energy_assessments TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, TRIGGER ON voltgrid.session_energy_records TO 'vg55_owner'@'localhost';
GRANT SELECT ON voltgrid.station_status_history TO 'vg55_owner'@'localhost';
GRANT SELECT, UPDATE ON voltgrid.stations TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE, TRIGGER ON voltgrid.tariff_versions TO 'vg55_owner'@'localhost';
GRANT SELECT, UPDATE ON voltgrid.tariffs TO 'vg55_owner'@'localhost';
GRANT SELECT, UPDATE ON voltgrid.technicians TO 'vg55_owner'@'localhost';
GRANT SELECT, UPDATE ON voltgrid.users TO 'vg55_owner'@'localhost';
GRANT SELECT ON voltgrid.vehicle_model_connectors TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.vehicle_ownerships TO 'vg55_owner'@'localhost';
GRANT SELECT, UPDATE ON voltgrid.vehicles TO 'vg55_owner'@'localhost';

-- Execution of the unchanged Phase 5.4 routines under the gateway's definer context.
GRANT EXECUTE ON PROCEDURE voltgrid.vg_assess_energy TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_audit TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_charging TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_charging_limit TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_check_admission TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_claim TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_deactivate_customer TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_fault TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_issue_charge TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_lock_scope TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_lock_target TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_lock_target_vehicles TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_maintenance TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_meter TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_meter_flag TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_payment TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_pick_reading TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_publish_tariff TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_refund TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_reservation TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_return_to_service TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_transfer_ownership TO 'vg55_owner'@'localhost';
