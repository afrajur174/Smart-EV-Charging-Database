DELIMITER $$

CREATE PROCEDURE voltgrid.vg_lock_target(
    IN p_station INT UNSIGNED, IN p_port INT UNSIGNED, OUT p_scope INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    DECLARE v_station INT UNSIGNED;
    DECLARE v_port INT UNSIGNED;
    DECLARE v_guard INT UNSIGNED;
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE ports CURSOR FOR
        SELECT port_id FROM voltgrid.charging_ports
        WHERE station_id = p_scope AND (p_port IS NULL OR port_id = p_port) ORDER BY port_id;
    IF (p_station IS NULL) = (p_port IS NULL)
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_TARGET'; END IF;
    SET v_station = p_station;
    IF p_port IS NOT NULL THEN
        SELECT station_id INTO v_station FROM voltgrid.charging_ports WHERE port_id = p_port;
    END IF;
    SELECT station_id INTO p_scope FROM voltgrid.stations WHERE station_id = v_station FOR UPDATE;
    IF p_scope IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARGET_NOT_FOUND'; END IF;
    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
        OPEN ports;
        next_port: LOOP
            FETCH ports INTO v_port;
            IF v_done THEN LEAVE next_port; END IF;
            SELECT port_id INTO v_guard FROM voltgrid.charging_ports WHERE port_id = v_port FOR UPDATE;
        END LOOP;
        CLOSE ports;
    END;
    IF p_port IS NOT NULL AND v_guard IS NULL
    THEN SIGNAL SQLSTATE '40001' SET MESSAGE_TEXT = 'GUARD_SCOPE_CHANGED'; END IF;
END$$

CREATE PROCEDURE voltgrid.vg_lock_target_vehicles(
    IN p_scope INT UNSIGNED, IN p_port INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    DECLARE v_vehicle INT UNSIGNED;
    DECLARE v_guard INT UNSIGNED;
    DECLARE v_session BIGINT UNSIGNED;
    DECLARE v_locked_session BIGINT UNSIGNED;
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE affected CURSOR FOR
      SELECT DISTINCT o.vehicle_id FROM voltgrid.charging_sessions s
      JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
      JOIN voltgrid.charging_ports p ON p.port_id = s.port_id
      WHERE p.station_id = p_scope AND (p_port IS NULL OR s.port_id = p_port)
        AND s.session_state IN ('initiated','charging') ORDER BY o.vehicle_id;
    DECLARE sessions CURSOR FOR
      SELECT s.session_id FROM voltgrid.charging_sessions s JOIN voltgrid.charging_ports p USING (port_id)
      WHERE p.station_id = p_scope AND (p_port IS NULL OR s.port_id = p_port)
        AND s.session_state = 'charging' ORDER BY s.session_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    OPEN affected;
    next_vehicle: LOOP
        FETCH affected INTO v_vehicle;
        IF v_done THEN LEAVE next_vehicle; END IF;
        SELECT vehicle_id INTO v_guard FROM voltgrid.vehicles WHERE vehicle_id = v_vehicle FOR UPDATE;
    END LOOP;
    CLOSE affected;
    SET v_done = FALSE;
    OPEN sessions;
    next_session: LOOP
        FETCH sessions INTO v_session;
        IF v_done THEN LEAVE next_session; END IF;
        SELECT session_id INTO v_locked_session FROM voltgrid.charging_sessions
        WHERE session_id = v_session FOR UPDATE;
    END LOOP;
    CLOSE sessions;
END$$

CREATE PROCEDURE voltgrid.vg_fault(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_fault BIGINT UNSIGNED,
    IN p_station INT UNSIGNED, IN p_port INT UNSIGNED, IN p_class VARCHAR(24),
    IN p_occurred DATETIME(6), IN p_evidence VARCHAR(96) CHARACTER SET ascii
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'FAULT';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_scope INT UNSIGNED;
    DECLARE v_station INT UNSIGNED;
    DECLARE v_port INT UNSIGNED;
    DECLARE v_fault BIGINT UNSIGNED;
    DECLARE v_state VARCHAR(24);
    DECLARE v_open DATETIME(6);
    DECLARE v_kind VARCHAR(24);
    DECLARE v_detected_class VARCHAR(24);
    DECLARE v_now DATETIME(6);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_fault, p_station, p_port, p_class, p_occurred, p_evidence) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_actor_type NOT IN ('administrator','system') OR p_action IS NULL
           OR CAST(p_action AS BINARY) NOT IN ('record','acknowledge','escalate')
           OR p_evidence IS NULL OR LENGTH(p_evidence) = 0 OR REGEXP_LIKE(p_evidence,'[^A-Z0-9_:-]','c')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_FAULT'; END IF;
        IF p_action = 'record' THEN
            IF p_fault IS NOT NULL OR p_class IS NULL OR CAST(p_class AS BINARY) NOT IN ('nonblocking','blocking','critical')
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_FAULT'; END IF;
            SET v_station = p_station, v_port = p_port;
        ELSE
            IF p_station IS NOT NULL OR p_port IS NOT NULL OR p_occurred IS NOT NULL OR p_fault IS NULL
               OR (p_action = 'acknowledge' AND p_class IS NOT NULL) OR
                  (p_action = 'escalate' AND (p_class IS NULL OR CAST(p_class AS BINARY) NOT IN ('blocking','critical')))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_FAULT'; END IF;
            SELECT station_id,port_id INTO v_station,v_port FROM voltgrid.fault_events WHERE fault_id = p_fault;
            IF v_station IS NULL AND v_port IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FAULT_NOT_FOUND'; END IF;
        END IF;
        CALL voltgrid.vg_lock_target(v_station,v_port,v_scope);
        IF p_class = 'critical' THEN CALL voltgrid.vg_lock_target_vehicles(v_scope,v_port); END IF;
        SET v_now = SYSDATE(6);
        IF p_occurred IS NOT NULL AND p_occurred > v_now THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_OCCURRENCE'; END IF;
        IF p_class = 'critical' THEN
            -- Close already due sessions before attributing a new fault.
            UPDATE voltgrid.charging_sessions s JOIN voltgrid.charging_ports p ON p.port_id = s.port_id
               SET s.session_state = 'completed', s.terminal_at = s.authorized_until, s.end_reason = 'AUTHORIZED_END'
             WHERE p.station_id = v_scope AND (v_port IS NULL OR s.port_id = v_port)
               AND s.session_state = 'charging' AND s.authorized_until <= v_now;
        END IF;
        IF p_action = 'record' THEN
            SET v_fault = UUID_SHORT();
            INSERT INTO voltgrid.fault_events
               (fault_id,station_id,port_id,occurred_at,detected_at,detected_class,fault_state,description)
            VALUES (v_fault,v_station,v_port,p_occurred,v_now,p_class,'detected',p_evidence);
        ELSE
            SET v_fault = p_fault;
            SELECT fault_state,detected_class INTO v_state,v_detected_class
             FROM voltgrid.fault_events WHERE fault_id = p_fault FOR UPDATE;
            IF v_state = 'cleared' OR (p_action = 'acknowledge' AND v_state <> 'detected')
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_FAULT_TRANSITION'; END IF;
            IF p_action = 'acknowledge' THEN
                UPDATE voltgrid.fault_events SET fault_state = 'acknowledged' WHERE fault_id = p_fault;
            ELSE
                SELECT block_from,block_kind INTO v_open,v_kind FROM voltgrid.fault_blocks
                 WHERE fault_id = p_fault AND block_until IS NULL FOR UPDATE;
                IF v_kind = 'critical' OR v_kind = p_class OR (v_kind IS NULL AND v_detected_class = 'critical')
                THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_FAULT_ESCALATION'; END IF;
                IF v_open IS NOT NULL THEN
                    UPDATE voltgrid.fault_blocks SET block_until = v_now WHERE fault_id = p_fault AND block_from = v_open;
                END IF;
            END IF;
        END IF;
        IF p_class IN ('blocking','critical') THEN
            INSERT INTO voltgrid.fault_blocks (fault_id,block_from,block_kind) VALUES (v_fault,v_now,p_class);
        END IF;
        IF p_class = 'critical' THEN
            UPDATE voltgrid.charging_sessions s JOIN voltgrid.charging_ports p ON p.port_id = s.port_id
               SET s.session_state = 'interrupted',s.terminal_at = v_now,
                   s.primary_fault_id = v_fault,s.end_reason = 'CRITICAL_FAULT'
             WHERE p.station_id = v_scope AND (v_port IS NULL OR s.port_id = v_port) AND s.session_state = 'charging';
        END IF;
        CALL voltgrid.vg_audit(p_actor_type,p_actor,'FAULT',CAST(v_fault AS CHAR),'FAULT_EVIDENCE',p_key,p_evidence,v_now);
        SET v_ref = v_fault;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'FAULT', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

CREATE PROCEDURE voltgrid.vg_return_to_service(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_fault BIGINT UNSIGNED, IN p_safety_ref VARBINARY(96)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'RETURN_TO_SERVICE';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_scope INT UNSIGNED;
    DECLARE v_station INT UNSIGNED;
    DECLARE v_port INT UNSIGNED;
    DECLARE v_state VARCHAR(24);
    DECLARE v_now DATETIME(6);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_fault, HEX(p_safety_ref)) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_actor_type <> 'administrator' OR p_fault IS NULL OR p_safety_ref IS NULL OR LENGTH(p_safety_ref) = 0
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CLEARANCE_DENIED'; END IF;
        SELECT station_id,port_id INTO v_station,v_port FROM voltgrid.fault_events WHERE fault_id = p_fault;
        IF v_station IS NULL AND v_port IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FAULT_NOT_FOUND'; END IF;
        CALL voltgrid.vg_lock_target(v_station,v_port,v_scope);
        SELECT fault_state INTO v_state FROM voltgrid.fault_events WHERE fault_id = p_fault FOR UPDATE;
        IF v_state NOT IN ('detected','acknowledged') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FAULT_ALREADY_CLEARED'; END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks WHERE fault_id = p_fault AND task_state = 'in_progress')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LINKED_MAINTENANCE_ACTIVE'; END IF;
        SET v_now = SYSDATE(6);
        UPDATE voltgrid.fault_events SET fault_state = 'cleared',cleared_at = v_now WHERE fault_id = p_fault;
        UPDATE voltgrid.fault_blocks SET block_until = v_now WHERE fault_id = p_fault AND block_until IS NULL;
        IF EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks m LEFT JOIN voltgrid.charging_ports p ON p.port_id = m.port_id
             WHERE m.task_state = 'in_progress' AND (m.station_id = v_scope OR (p.station_id = v_scope AND (v_port IS NULL OR p.port_id = v_port))))
           OR EXISTS (SELECT 1 FROM voltgrid.fault_events f JOIN voltgrid.fault_blocks b USING (fault_id)
               LEFT JOIN voltgrid.charging_ports p ON p.port_id = f.port_id
              WHERE b.block_from <= v_now AND (b.block_until IS NULL OR b.block_until > v_now)
                AND (f.station_id = v_scope OR (p.station_id = v_scope AND (v_port IS NULL OR p.port_id = v_port))))
           OR NOT EXISTS (SELECT 1 FROM voltgrid.station_status_history WHERE station_id = v_scope
                AND effective_from <= v_now AND (effective_to IS NULL OR effective_to > v_now) AND admin_state = 'in_service')
           OR EXISTS (SELECT 1 FROM voltgrid.charging_ports p WHERE p.station_id = v_scope AND (v_port IS NULL OR p.port_id = v_port)
                 AND NOT EXISTS (SELECT 1 FROM voltgrid.port_status_history h WHERE h.port_id = p.port_id AND h.admin_state = 'in_service'
                   AND h.effective_from <= v_now AND (h.effective_to IS NULL OR h.effective_to > v_now)))
        THEN SET v_code = 'CLEARED_STILL_BLOCKED'; END IF;
        CALL voltgrid.vg_audit(p_actor_type,p_actor,'FAULT',CAST(p_fault AS CHAR),'CLEARANCE_EVIDENCE',p_key,
                               CONCAT('REF:',HEX(p_safety_ref)),v_now);
        SET v_ref = p_fault;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'FAULT', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;
