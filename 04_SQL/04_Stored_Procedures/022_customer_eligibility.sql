DELIMITER $$

CREATE PROCEDURE voltgrid.vg_deactivate_customer(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_user INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'CUSTOMER_DEACTIVATE';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_eligibility VARCHAR(24);
    DECLARE v_plan_at DATETIME(6);
    DECLARE v_now DATETIME(6);
    DECLARE v_recorded_at DATETIME(6);
    DECLARE v_id INT UNSIGNED;
    DECLARE v_locked INT UNSIGNED;
    DECLARE v_rank TINYINT;
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE guards CURSOR FOR
      SELECT 2, p.station_id FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
        JOIN voltgrid.charging_ports p USING (port_id)
        WHERE o.user_id = p_user AND r.booking_state = 'confirmed' AND r.booked_from > v_plan_at
      UNION DISTINCT
      SELECT 3, r.port_id FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
        WHERE o.user_id = p_user AND r.booking_state = 'confirmed' AND r.booked_from > v_plan_at
      UNION DISTINCT
      SELECT 4, o.vehicle_id FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
        WHERE o.user_id = p_user AND r.booking_state = 'confirmed' AND r.booked_from > v_plan_at
      ORDER BY 1,2;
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

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_user) AS CHAR), 256));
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

        IF p_actor_type <> 'administrator' OR p_user IS NULL OR p_user = 0
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_DEACTIVATION'; END IF;
        SELECT eligibility INTO v_eligibility FROM voltgrid.users WHERE user_id = p_user FOR UPDATE;
        IF v_eligibility IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'USER_NOT_FOUND'; END IF;
        IF v_eligibility <> 'active' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ALREADY_DEACTIVATED'; END IF;
        SET v_plan_at = SYSDATE(6);
        BEGIN
            DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
            OPEN guards;
            scope_loop: LOOP
                FETCH guards INTO v_rank,v_id;
                IF v_done THEN LEAVE scope_loop; END IF;
                IF v_rank = 2 THEN
                    SELECT station_id INTO v_locked FROM voltgrid.stations WHERE station_id = v_id FOR UPDATE;
                ELSEIF v_rank = 3 THEN
                    SELECT port_id INTO v_locked FROM voltgrid.charging_ports WHERE port_id = v_id FOR UPDATE;
                ELSE
                    SELECT vehicle_id INTO v_locked FROM voltgrid.vehicles WHERE vehicle_id = v_id FOR UPDATE;
                END IF;
            END LOOP;
            CLOSE guards;
        END;
        SET v_now = GREATEST(v_plan_at, SYSDATE(6));
        UPDATE voltgrid.users SET eligibility = 'deactivated' WHERE user_id = p_user;
        UPDATE voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
           SET r.booking_state = 'canceled', r.closed_at = v_now, r.close_reason = 'CUSTOMER_DEACTIVATED'
         WHERE o.user_id = p_user AND r.booking_state = 'confirmed' AND r.booked_from > v_now;
        SET v_recorded_at = SYSDATE(6);
        INSERT INTO voltgrid.audit_logs (audit_id,actor_type,actor_ref,actor_label,target_type,target_ref,
                                         action_code,event_at,recorded_at,correlation_key,detail)
        SELECT UUID_SHORT(),p_actor_type,p_actor,p_actor_type,'RESERVATION',CAST(r.reservation_id AS CHAR),
               'ELIGIBILITY_CANCEL',v_now,v_recorded_at,p_key,'CUSTOMER_DEACTIVATED'
          FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
         WHERE o.user_id = p_user AND r.booking_state = 'canceled' AND r.closed_at = v_now
           AND r.close_reason = 'CUSTOMER_DEACTIVATED';
        SET v_ref = p_user;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'CUSTOMER', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;
