DELIMITER $$

-- The calling transaction takes the receipt lock before entering this helper.
CREATE PROCEDURE voltgrid.vg_lock_scope(
    IN p_port INT UNSIGNED, IN p_ownership INT UNSIGNED,
    OUT p_customer INT UNSIGNED, OUT p_station INT UNSIGNED,
    OUT p_vehicle INT UNSIGNED, OUT p_connector INT UNSIGNED, OUT p_operator INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    DECLARE v_guard INT UNSIGNED;
    SELECT user_id,vehicle_id INTO p_customer,p_vehicle
      FROM voltgrid.vehicle_ownerships WHERE ownership_id = p_ownership;
    SELECT station_id,connector_type_id INTO p_station,p_connector
      FROM voltgrid.charging_ports WHERE port_id = p_port;
    IF p_customer IS NULL OR p_station IS NULL
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SCOPE_NOT_FOUND'; END IF;

    SELECT user_id INTO v_guard FROM voltgrid.users WHERE user_id = p_customer FOR UPDATE;
    SELECT operator_id INTO p_operator FROM voltgrid.stations WHERE station_id = p_station FOR UPDATE;
    SELECT port_id INTO v_guard FROM voltgrid.charging_ports WHERE port_id = p_port FOR UPDATE;
    SELECT vehicle_id INTO v_guard FROM voltgrid.vehicles WHERE vehicle_id = p_vehicle FOR UPDATE;
    IF NOT EXISTS (SELECT 1 FROM voltgrid.vehicle_ownerships
        WHERE ownership_id = p_ownership AND user_id = p_customer AND vehicle_id = p_vehicle)
       OR NOT EXISTS (SELECT 1 FROM voltgrid.charging_ports
        WHERE port_id = p_port AND station_id = p_station AND connector_type_id = p_connector)
    THEN SIGNAL SQLSTATE '40001' SET MESSAGE_TEXT = 'GUARD_SCOPE_CHANGED'; END IF;
END$$

CREATE PROCEDURE voltgrid.vg_check_admission(
    IN p_port INT UNSIGNED, IN p_station INT UNSIGNED, IN p_vehicle INT UNSIGNED,
    IN p_ownership INT UNSIGNED, IN p_customer INT UNSIGNED, IN p_connector INT UNSIGNED,
    IN p_instant DATETIME(6)
)
SQL SECURITY INVOKER
READS SQL DATA
BEGIN
    IF NOT EXISTS (SELECT 1 FROM voltgrid.users WHERE user_id = p_customer AND eligibility = 'active')
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CUSTOMER_INELIGIBLE'; END IF;
    IF (SELECT COUNT(*) FROM voltgrid.vehicle_ownerships WHERE vehicle_id = p_vehicle
        AND valid_from <= p_instant AND (valid_to IS NULL OR valid_to > p_instant)) <> 1
       OR NOT EXISTS (SELECT 1 FROM voltgrid.vehicle_ownerships WHERE ownership_id = p_ownership
        AND valid_from <= p_instant AND (valid_to IS NULL OR valid_to > p_instant))
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_OWNERSHIP'; END IF;
    IF NOT EXISTS (SELECT 1 FROM voltgrid.vehicles v JOIN voltgrid.vehicle_model_connectors m USING (model_id)
                    WHERE v.vehicle_id = p_vehicle AND m.connector_type_id = p_connector)
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INCOMPATIBLE_CONNECTOR'; END IF;
    IF (SELECT COUNT(*) FROM voltgrid.station_status_history WHERE station_id = p_station
           AND effective_from <= p_instant AND (effective_to IS NULL OR effective_to > p_instant)) <> 1
       OR NOT EXISTS (SELECT 1 FROM voltgrid.station_status_history WHERE station_id = p_station
           AND effective_from <= p_instant AND (effective_to IS NULL OR effective_to > p_instant)
           AND admin_state = 'in_service')
       OR (SELECT COUNT(*) FROM voltgrid.port_status_history WHERE port_id = p_port
           AND effective_from <= p_instant AND (effective_to IS NULL OR effective_to > p_instant)) <> 1
       OR NOT EXISTS (SELECT 1 FROM voltgrid.port_status_history WHERE port_id = p_port
           AND effective_from <= p_instant AND (effective_to IS NULL OR effective_to > p_instant)
           AND admin_state = 'in_service')
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PORT_OUT_OF_SERVICE'; END IF;
    IF EXISTS (SELECT 1 FROM voltgrid.fault_events f JOIN voltgrid.fault_blocks b USING (fault_id)
               WHERE (f.station_id = p_station OR f.port_id = p_port)
                 AND b.block_from <= p_instant AND (b.block_until IS NULL OR b.block_until > p_instant))
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PORT_FAULT_BLOCK'; END IF;
    IF EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks
               WHERE (station_id = p_station OR port_id = p_port) AND task_state = 'in_progress')
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PORT_MAINTENANCE'; END IF;
END$$

CREATE PROCEDURE voltgrid.vg_charging_limit(
    IN p_port INT UNSIGNED, IN p_station INT UNSIGNED, IN p_ownership INT UNSIGNED,
    IN p_vehicle INT UNSIGNED, IN p_reservation BIGINT UNSIGNED,
    IN p_now DATETIME(6), OUT p_ends DATETIME(6)
)
SQL SECURITY INVOKER
READS SQL DATA
BEGIN
    DECLARE v_next DATETIME(6);
    IF p_reservation IS NOT NULL THEN
        SELECT booked_until INTO p_ends FROM voltgrid.reservations
         WHERE reservation_id = p_reservation AND port_id = p_port AND ownership_id = p_ownership
           AND booking_state = 'confirmed' AND booked_from <= p_now
           AND p_now < booked_from + INTERVAL 15 MINUTE AND p_now < booked_until;
        IF p_ends IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RESERVATION_NOT_STARTABLE'; END IF;
    ELSE
        IF EXISTS (SELECT 1 FROM voltgrid.reservations WHERE port_id = p_port AND booking_state = 'confirmed'
                     AND booked_from <= p_now AND p_now < booked_until AND p_now < booked_from + INTERVAL 15 MINUTE)
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RESERVATION_PROTECTED'; END IF;
        SET p_ends = p_now + INTERVAL 60 MINUTE;
        SELECT MIN(booked_from) INTO v_next FROM voltgrid.reservations
         WHERE port_id = p_port AND booking_state = 'confirmed' AND booked_from > p_now;
        IF v_next IS NOT NULL THEN SET p_ends = LEAST(p_ends,v_next - INTERVAL 10 MINUTE); END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
            WHERE o.vehicle_id = p_vehicle AND r.booking_state = 'confirmed'
              AND r.booked_from <= p_now AND p_now < r.booked_until
              AND p_now < r.booked_from + INTERVAL 15 MINUTE)
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'VEHICLE_BOOKING_PROTECTED'; END IF;
        SELECT MIN(r.booked_from) INTO v_next
         FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
         WHERE o.vehicle_id = p_vehicle AND r.booking_state = 'confirmed' AND r.booked_from > p_now;
        IF v_next IS NOT NULL THEN SET p_ends = LEAST(p_ends,v_next); END IF;
    END IF;
    IF EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks WHERE (station_id = p_station OR port_id = p_port)
              AND task_state = 'planned' AND planned_from <= p_now AND planned_until > p_now)
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PORT_MAINTENANCE'; END IF;
    SELECT MIN(planned_from) INTO v_next FROM voltgrid.maintenance_tasks
     WHERE (station_id = p_station OR port_id = p_port) AND task_state = 'planned' AND planned_from > p_now;
    IF v_next IS NOT NULL THEN SET p_ends = LEAST(p_ends,v_next); END IF;
    IF p_ends <= p_now THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'EMPTY_CHARGING_WINDOW'; END IF;
END$$

DELIMITER ;
