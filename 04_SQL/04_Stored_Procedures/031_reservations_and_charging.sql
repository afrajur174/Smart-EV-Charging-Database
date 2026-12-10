DELIMITER $$

CREATE PROCEDURE voltgrid.vg_reservation(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_reservation BIGINT UNSIGNED,
    IN p_port INT UNSIGNED, IN p_ownership INT UNSIGNED, IN p_from DATETIME(6), IN p_to DATETIME(6)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'RESERVATION';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_customer INT UNSIGNED;
    DECLARE v_station INT UNSIGNED;
    DECLARE v_vehicle INT UNSIGNED;
    DECLARE v_connector INT UNSIGNED;
    DECLARE v_operator INT UNSIGNED;
    DECLARE v_now DATETIME(6);
    DECLARE v_port INT UNSIGNED;
    DECLARE v_ownership INT UNSIGNED;
    DECLARE v_state VARCHAR(24);
    DECLARE v_from DATETIME(6);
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

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_reservation, p_port, p_ownership, p_from, p_to) AS CHAR), 256));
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

        IF p_action IS NULL OR CAST(p_action AS BINARY) NOT IN ('confirm','cancel','expire')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_RESERVATION'; END IF;
        IF p_action = 'confirm' THEN
            IF p_reservation IS NOT NULL OR p_port IS NULL OR p_ownership IS NULL OR p_from IS NULL OR p_to IS NULL
               OR TIMESTAMPDIFF(MICROSECOND,p_from,p_to) NOT BETWEEN 1800000000 AND 7200000000
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_BOOKING_WINDOW'; END IF;
            SET v_port = p_port, v_ownership = p_ownership;
        ELSE
            IF p_reservation IS NULL OR p_port IS NOT NULL OR p_ownership IS NOT NULL OR p_from IS NOT NULL OR p_to IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_RESERVATION'; END IF;
            SELECT port_id,ownership_id INTO v_port,v_ownership FROM voltgrid.reservations WHERE reservation_id = p_reservation;
            IF v_port IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BOOKING_NOT_FOUND'; END IF;
        END IF;
        CALL voltgrid.vg_lock_scope(v_port,v_ownership,v_customer,v_station,v_vehicle,v_connector,v_operator);
        SET v_now = SYSDATE(6);
        IF (p_action = 'expire' AND p_actor_type NOT IN ('administrator','system'))
           OR (p_action <> 'expire' AND (p_actor_type <> 'customer' OR p_actor <> CAST(v_customer AS CHAR)))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RESERVATION_DENIED'; END IF;
        IF p_action = 'confirm' THEN
            CALL voltgrid.vg_check_admission(v_port,v_station,v_vehicle,v_ownership,v_customer,v_connector,v_now);
            IF TIMESTAMPDIFF(MICROSECOND,v_now,p_from) NOT BETWEEN 0 AND 604800000000
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_BOOKING_HORIZON'; END IF;
            IF EXISTS (SELECT 1 FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
                 WHERE (r.port_id = v_port OR o.vehicle_id = v_vehicle) AND r.booking_state = 'confirmed'
                   AND r.booked_from < p_to AND r.booked_until > p_from AND r.booked_from + INTERVAL 15 MINUTE > v_now)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BOOKING_CONFLICT'; END IF;
            IF EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks
                 WHERE (station_id = v_station OR port_id = v_port) AND task_state = 'planned'
                   AND planned_from < p_to AND planned_until > p_from)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MAINTENANCE_CONFLICT'; END IF;
            IF EXISTS (SELECT 1 FROM voltgrid.charging_sessions s JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
                 WHERE (s.port_id = v_port OR o.vehicle_id = v_vehicle)
                   AND ((s.session_state = 'charging' AND s.started_at < p_to
                         AND (CASE WHEN s.port_id = v_port AND s.reservation_id IS NULL
                               THEN s.authorized_until + INTERVAL 10 MINUTE ELSE s.authorized_until END) > p_from)
             OR (s.session_state = 'initiated' AND s.initiated_at + INTERVAL 2 MINUTE > v_now
                 AND p_from < CASE WHEN s.port_id = v_port THEN s.initiated_at + INTERVAL 12 MINUTE
                                   ELSE s.initiated_at + INTERVAL 2 MINUTE END)))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHARGING_CLAIM_CONFLICT'; END IF;
            SET v_ref = UUID_SHORT();
            INSERT INTO voltgrid.reservations (reservation_id,port_id,ownership_id,requested_at,booked_from,booked_until,booking_state)
            VALUES (CAST(v_ref AS UNSIGNED),v_port,v_ownership,v_now,p_from,p_to,'confirmed');
        ELSE
            SELECT booking_state,booked_from INTO v_state,v_from FROM voltgrid.reservations
             WHERE reservation_id = p_reservation AND port_id = v_port AND ownership_id = v_ownership FOR UPDATE;
            IF v_state IS NULL OR v_state <> 'confirmed'
               OR (p_action = 'expire' AND v_now < v_from + INTERVAL 15 MINUTE)
               OR (p_action = 'cancel' AND v_now >= v_from + INTERVAL 15 MINUTE)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_BOOKING_TRANSITION'; END IF;
            UPDATE voltgrid.reservations
               SET booking_state = IF(p_action = 'expire','expired','canceled'), closed_at = v_now,
                   close_reason = IF(p_action = 'expire','GRACE_ELAPSED','CUSTOMER_WITHDRAWAL')
             WHERE reservation_id = p_reservation;
            SET v_ref = p_reservation;
        END IF;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'RESERVATION', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

CREATE PROCEDURE voltgrid.vg_charging(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_session BIGINT UNSIGNED, IN p_port INT UNSIGNED,
    IN p_ownership INT UNSIGNED, IN p_reservation BIGINT UNSIGNED,
    IN p_initiation_key VARBINARY(96), IN p_meter VARBINARY(96)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'CHARGING';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_customer INT UNSIGNED;
    DECLARE v_station INT UNSIGNED;
    DECLARE v_vehicle INT UNSIGNED;
    DECLARE v_connector INT UNSIGNED;
    DECLARE v_operator INT UNSIGNED;
    DECLARE v_now DATETIME(6);
    DECLARE v_port INT UNSIGNED;
    DECLARE v_ownership INT UNSIGNED;
    DECLARE v_state VARCHAR(24);
    DECLARE v_initiated DATETIME(6);
    DECLARE v_ends DATETIME(6);
    DECLARE v_family INT UNSIGNED;
    DECLARE v_tariff INT UNSIGNED;
    DECLARE v_reserved BIGINT UNSIGNED;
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

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_session, p_port, p_ownership, p_reservation, HEX(p_initiation_key), HEX(p_meter)) AS CHAR), 256));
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

        IF p_action IS NULL OR CAST(p_action AS BINARY) NOT IN ('initiate','start','fail','timeout','complete','interrupt')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CHARGING_ACTION'; END IF;
        IF p_action = 'initiate' THEN
            IF p_session IS NOT NULL OR p_port IS NULL OR p_ownership IS NULL OR p_initiation_key IS NOT NULL OR p_meter IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_INITIATION'; END IF;
            SET v_port = p_port, v_ownership = p_ownership;
        ELSE
            IF p_session IS NULL OR p_port IS NOT NULL OR p_ownership IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CHARGING_ACTION'; END IF;
            SELECT port_id,ownership_id INTO v_port,v_ownership FROM voltgrid.charging_sessions WHERE session_id = p_session;
            IF v_port IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_FOUND'; END IF;
        END IF;
        CALL voltgrid.vg_lock_scope(v_port,v_ownership,v_customer,v_station,v_vehicle,v_connector,v_operator);
        IF (p_actor_type = 'customer' AND (p_actor <> CAST(v_customer AS CHAR) OR p_action NOT IN ('initiate','complete')))
           OR p_actor_type NOT IN ('customer','administrator','system')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_DENIED'; END IF;

        IF p_action = 'start' THEN
            IF p_initiation_key IS NULL OR OCTET_LENGTH(p_initiation_key) = 0 OR p_meter IS NULL OR OCTET_LENGTH(p_meter) = 0
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_START'; END IF;
            IF NOT EXISTS (SELECT 1 FROM voltgrid.operation_requests WHERE operation_code = 'CHARGING'
                AND request_key = p_initiation_key AND result_code = 'OK'
                AND result_ref = CONCAT(p_session,'/',COALESCE(p_reservation,0)))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INITIATION_MISMATCH'; END IF;
            SELECT tariff_id INTO v_family FROM voltgrid.tariffs
             WHERE operator_id = v_operator AND connector_type_id = v_connector FOR UPDATE;
            IF v_family IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARIFF_UNAVAILABLE'; END IF;
        END IF;
        SET v_now = SYSDATE(6);
        IF p_action IN ('initiate','start') THEN
            CALL voltgrid.vg_check_admission(v_port,v_station,v_vehicle,v_ownership,v_customer,v_connector,v_now);
            CALL voltgrid.vg_charging_limit(v_port,v_station,v_ownership,v_vehicle,p_reservation,v_now,v_ends);
            IF EXISTS (SELECT 1 FROM voltgrid.charging_sessions s JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
                WHERE (s.port_id = v_port OR o.vehicle_id = v_vehicle)
                  AND (p_session IS NULL OR s.session_id <> p_session) AND s.session_state IN ('initiated','charging'))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_CLAIMED'; END IF;
        END IF;

        IF p_action = 'initiate' THEN
            SET v_ref = UUID_SHORT();
            INSERT INTO voltgrid.charging_sessions (session_id,port_id,ownership_id,session_state,initiated_at)
            VALUES (CAST(v_ref AS UNSIGNED),v_port,v_ownership,'initiated',v_now);
            SET v_ref = CONCAT(v_ref,'/',COALESCE(p_reservation,0));
        ELSEIF p_action = 'start' THEN
            IF p_reservation IS NOT NULL THEN
                SELECT reservation_id INTO v_reserved FROM voltgrid.reservations
                 WHERE reservation_id = p_reservation AND booking_state = 'confirmed' FOR UPDATE;
                IF v_reserved IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RESERVATION_NOT_STARTABLE'; END IF;
            END IF;
            SELECT session_state,initiated_at INTO v_state,v_initiated FROM voltgrid.charging_sessions
             WHERE session_id = p_session AND port_id = v_port AND ownership_id = v_ownership FOR UPDATE;
            IF v_state IS NULL OR v_state <> 'initiated' OR v_now >= v_initiated + INTERVAL 2 MINUTE
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'STARTUP_NOT_AVAILABLE'; END IF;
            IF (SELECT COUNT(*) FROM voltgrid.tariff_versions WHERE tariff_id = v_family AND effective_from <= v_now
                AND (effective_to IS NULL OR effective_to > v_now) AND published_at <= v_now) <> 1
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARIFF_UNAVAILABLE'; END IF;
            SELECT tariff_version_id INTO v_tariff FROM voltgrid.tariff_versions WHERE tariff_id = v_family
              AND effective_from <= v_now AND (effective_to IS NULL OR effective_to > v_now) AND published_at <= v_now;
            IF v_reserved IS NOT NULL THEN
                UPDATE voltgrid.reservations SET booking_state = 'fulfilled', closed_at = v_now, close_reason = 'ACTUAL_START'
                 WHERE reservation_id = v_reserved;
            END IF;
            UPDATE voltgrid.charging_sessions SET session_state = 'charging', started_at = v_now,
                   authorized_until = v_ends, tariff_version_id = v_tariff, reservation_id = v_reserved, meter_identity = p_meter
             WHERE session_id = p_session;
            SET v_ref = p_session;
        ELSE
            IF p_reservation IS NOT NULL OR p_meter IS NOT NULL OR p_initiation_key IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CHARGING_ACTION'; END IF;
            SELECT session_state,initiated_at,authorized_until INTO v_state,v_initiated,v_ends
              FROM voltgrid.charging_sessions WHERE session_id = p_session FOR UPDATE;
            IF p_action IN ('fail','timeout') THEN
                IF v_state <> 'initiated' OR (p_action = 'timeout' AND v_now < v_initiated + INTERVAL 2 MINUTE)
                THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_STARTUP_OUTCOME'; END IF;
                UPDATE voltgrid.charging_sessions SET session_state = 'failed', terminal_at = v_now,
                       end_reason = IF(p_action = 'timeout','STARTUP_TIMEOUT','STARTUP_FAILURE') WHERE session_id = p_session;
            ELSE
                IF v_state <> 'charging' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_STOP'; END IF;
                UPDATE voltgrid.charging_sessions SET
                   session_state = IF(p_action = 'interrupt' AND v_now < v_ends,'interrupted','completed'),
                   terminal_at = LEAST(v_now,v_ends),
                   end_reason = CASE WHEN v_now >= v_ends THEN 'AUTHORIZED_END'
                                     WHEN p_action = 'interrupt' THEN 'MANUAL_INTERRUPTION' ELSE 'COMPLETED' END
                 WHERE session_id = p_session;
            END IF;
            SET v_ref = p_session;
        END IF;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'SESSION', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;
