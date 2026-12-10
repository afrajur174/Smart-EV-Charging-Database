DELIMITER $$

CREATE PROCEDURE voltgrid.vg_maintenance(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_task BIGINT UNSIGNED, IN p_station INT UNSIGNED,
    IN p_port INT UNSIGNED, IN p_tech INT UNSIGNED, IN p_fault BIGINT UNSIGNED,
    IN p_from DATETIME(6), IN p_to DATETIME(6), IN p_outcome VARCHAR(96) CHARACTER SET ascii
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'MAINTENANCE';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_scope INT UNSIGNED;
    DECLARE v_station INT UNSIGNED;
    DECLARE v_port INT UNSIGNED;
    DECLARE v_tech INT UNSIGNED;
    DECLARE v_guard INT UNSIGNED;
    DECLARE v_state VARCHAR(24);
    DECLARE v_from DATETIME(6);
    DECLARE v_to DATETIME(6);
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

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_task, p_station, p_port, p_tech, p_fault, p_from, p_to, p_outcome) AS CHAR), 256));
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

        IF p_action IS NULL OR CAST(p_action AS BINARY) NOT IN ('plan','assign','start','complete','abort','cancel')
           OR p_actor_type NOT IN ('administrator','technician')
           OR (p_actor_type = 'technician' AND p_action NOT IN ('start','complete','abort'))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_MAINTENANCE'; END IF;
        IF p_action = 'plan' THEN
            IF p_task IS NOT NULL OR p_from IS NULL OR p_to IS NULL OR p_to <= p_from OR p_outcome IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_MAINTENANCE_PLAN'; END IF;
            SET v_station = p_station, v_port = p_port, v_tech = p_tech, v_from = p_from, v_to = p_to;
        ELSE
            IF p_task IS NULL OR p_station IS NOT NULL OR p_port IS NOT NULL OR p_fault IS NOT NULL OR p_from IS NOT NULL OR p_to IS NOT NULL
               OR (p_action = 'assign' AND p_tech IS NULL) OR (p_action <> 'assign' AND p_tech IS NOT NULL)
               OR (p_action IN ('complete','abort','cancel') AND (p_outcome IS NULL OR LENGTH(p_outcome) = 0
                   OR REGEXP_LIKE(p_outcome,'[^A-Z0-9_:-]','c')))
               OR (p_action NOT IN ('complete','abort','cancel') AND p_outcome IS NOT NULL)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_MAINTENANCE'; END IF;
            SELECT station_id,port_id INTO v_station,v_port FROM voltgrid.maintenance_tasks WHERE task_id = p_task;
            IF v_station IS NULL AND v_port IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TASK_NOT_FOUND'; END IF;
        END IF;
        CALL voltgrid.vg_lock_target(v_station,v_port,v_scope);
        IF p_task IS NOT NULL THEN
            SELECT technician_id,planned_from,planned_until INTO v_tech,v_from,v_to
             FROM voltgrid.maintenance_tasks WHERE task_id = p_task;
        END IF;
        IF v_tech IS NOT NULL THEN
            SELECT technician_id INTO v_guard FROM voltgrid.technicians
             WHERE technician_id = IF(p_tech IS NULL, v_tech, LEAST(v_tech,p_tech)) FOR UPDATE;
            IF v_guard IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TECHNICIAN_NOT_FOUND'; END IF;
        END IF;
        IF p_tech IS NOT NULL AND (v_tech IS NULL OR v_tech <> p_tech) THEN
            SET v_guard = NULL;
            SELECT technician_id INTO v_guard FROM voltgrid.technicians
             WHERE technician_id = IF(v_tech IS NULL,p_tech,GREATEST(v_tech,p_tech)) FOR UPDATE;
            IF v_guard IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TECHNICIAN_NOT_FOUND'; END IF;
        END IF;
        IF p_actor_type = 'technician' AND (v_tech IS NULL OR p_actor <> CAST(v_tech AS CHAR))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MAINTENANCE_DENIED'; END IF;
        IF (p_action IN ('plan','assign') AND p_tech IS NOT NULL AND NOT EXISTS
            (SELECT 1 FROM voltgrid.technicians WHERE technician_id = p_tech AND active = 1))
           OR (p_action = 'start' AND v_tech IS NOT NULL AND NOT EXISTS
            (SELECT 1 FROM voltgrid.technicians WHERE technician_id = v_tech AND active = 1))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TECHNICIAN_INACTIVE'; END IF;
        SET v_now = SYSDATE(6);
        IF p_action IN ('plan','start') THEN
            IF p_action = 'plan' AND v_from < v_now
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_MAINTENANCE_PLAN'; END IF;
            IF p_action = 'start' AND (v_now < v_from OR v_now >= v_to)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'OUTSIDE_MAINTENANCE_PLAN'; END IF;
            IF EXISTS (SELECT 1 FROM voltgrid.reservations r JOIN voltgrid.charging_ports p USING (port_id)
                WHERE p.station_id = v_scope AND (v_port IS NULL OR p.port_id = v_port)
                  AND r.booking_state = 'confirmed' AND r.booked_from + INTERVAL 15 MINUTE > v_now
                  AND r.booked_from < v_to AND r.booked_until > GREATEST(v_from,v_now))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MAINTENANCE_BOOKING_CONFLICT'; END IF;
            IF EXISTS (SELECT 1 FROM voltgrid.charging_sessions s JOIN voltgrid.charging_ports p USING (port_id)
                WHERE p.station_id = v_scope AND (v_port IS NULL OR p.port_id = v_port)
                  AND ((s.session_state = 'charging' AND (p_action = 'start'
                                                     OR (s.started_at < v_to AND s.authorized_until > v_from)))
                    OR (s.session_state = 'initiated' AND v_now < s.initiated_at + INTERVAL 2 MINUTE
                                                     AND v_from < s.initiated_at + INTERVAL 2 MINUTE)))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MAINTENANCE_ACTIVE_CLAIM'; END IF;
        END IF;
        IF p_action = 'plan' THEN
            IF p_fault IS NOT NULL AND NOT EXISTS (SELECT 1 FROM voltgrid.fault_events WHERE fault_id = p_fault
                            AND station_id <=> v_station AND port_id <=> v_port)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MAINTENANCE_FAULT_MISMATCH'; END IF;
            SET v_ref = UUID_SHORT();
            INSERT INTO voltgrid.maintenance_tasks
              (task_id,station_id,port_id,technician_id,fault_id,task_kind,task_state,planned_from,planned_until)
            VALUES (CAST(v_ref AS UNSIGNED),v_station,v_port,v_tech,p_fault,
                    IF(p_fault IS NULL,'preventive','corrective'),'planned',v_from,v_to);
        ELSE
            SELECT task_state INTO v_state FROM voltgrid.maintenance_tasks WHERE task_id = p_task FOR UPDATE;
            IF p_action IN ('assign','start','cancel') AND v_state <> 'planned'
               OR p_action IN ('complete','abort') AND v_state <> 'in_progress'
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_MAINTENANCE_STATE'; END IF;
            IF p_action = 'assign' THEN
                UPDATE voltgrid.maintenance_tasks SET technician_id = p_tech WHERE task_id = p_task;
            ELSEIF p_action = 'start' THEN
                IF v_tech IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TECHNICIAN_REQUIRED'; END IF;
                IF EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks WHERE technician_id = v_tech
                           AND task_id <> p_task AND task_state = 'in_progress')
                THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TECHNICIAN_BUSY'; END IF;
                UPDATE voltgrid.maintenance_tasks SET task_state = 'in_progress', started_at = v_now WHERE task_id = p_task;
            ELSEIF p_action = 'cancel' THEN
                UPDATE voltgrid.maintenance_tasks SET task_state = 'canceled',outcome = p_outcome WHERE task_id = p_task;
            ELSE
                UPDATE voltgrid.maintenance_tasks SET task_state = IF(p_action = 'complete','completed','aborted'),
                          ended_at = v_now, outcome = p_outcome WHERE task_id = p_task;
            END IF;
            SET v_ref = p_task;
        END IF;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'MAINTENANCE', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;
