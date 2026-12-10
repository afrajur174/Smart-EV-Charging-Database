DELIMITER $$

CREATE PROCEDURE voltgrid.vg_transfer_ownership(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_vehicle INT UNSIGNED, IN p_old_user INT UNSIGNED,
    IN p_new_user INT UNSIGNED, IN p_ownership INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'OWNERSHIP_TRANSFER';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_lock BIGINT UNSIGNED;
    DECLARE v_eligible VARCHAR(24);
    DECLARE v_old_ownership INT UNSIGNED;
    DECLARE v_from DATETIME(6);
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

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_vehicle, p_old_user, p_new_user, p_ownership) AS CHAR), 256));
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

        IF p_actor_type <> 'administrator' OR p_vehicle IS NULL OR p_vehicle = 0
           OR p_old_user IS NULL OR p_new_user IS NULL OR p_old_user = p_new_user
           OR p_ownership IS NULL OR p_ownership = 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_TRANSFER';
        END IF;
        SELECT user_id INTO v_lock FROM voltgrid.users WHERE user_id = LEAST(p_old_user,p_new_user) FOR UPDATE;
        IF v_lock IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'USER_NOT_FOUND'; END IF;
        SET v_lock = NULL;
        SELECT user_id INTO v_lock FROM voltgrid.users WHERE user_id = GREATEST(p_old_user,p_new_user) FOR UPDATE;
        IF v_lock IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'USER_NOT_FOUND'; END IF;
        SELECT eligibility INTO v_eligible FROM voltgrid.users WHERE user_id = p_new_user;
        IF v_eligible <> 'active' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CUSTOMER_INELIGIBLE'; END IF;
        SET v_lock = NULL;
        SELECT vehicle_id INTO v_lock FROM voltgrid.vehicles WHERE vehicle_id = p_vehicle FOR UPDATE;
        IF v_lock IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'VEHICLE_NOT_FOUND'; END IF;
        SET v_now = SYSDATE(6);
        IF (SELECT COUNT(*) FROM voltgrid.vehicle_ownerships WHERE vehicle_id = p_vehicle
            AND valid_from <= v_now AND (valid_to IS NULL OR valid_to > v_now)) <> 1 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'OWNERSHIP_NOT_EXCLUSIVE';
        END IF;
        SELECT ownership_id, valid_from INTO v_old_ownership,v_from
          FROM voltgrid.vehicle_ownerships WHERE vehicle_id = p_vehicle AND user_id = p_old_user
           AND valid_to IS NULL AND valid_from < v_now FOR UPDATE;
        IF v_old_ownership IS NULL OR EXISTS (SELECT 1 FROM voltgrid.vehicle_ownerships
            WHERE vehicle_id = p_vehicle AND ownership_id <> v_old_ownership AND (valid_to IS NULL OR valid_to > v_now))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'OWNERSHIP_CONFLICT'; END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.charging_sessions s JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
                   WHERE o.vehicle_id = p_vehicle AND
                     (s.session_state = 'charging' OR
                      (s.session_state = 'initiated' AND v_now < s.initiated_at + INTERVAL 2 MINUTE)))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'VEHICLE_CLAIMED'; END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
                   WHERE o.vehicle_id = p_vehicle AND r.booking_state = 'confirmed'
                     AND r.booked_until > v_now AND r.booked_from + INTERVAL 15 MINUTE > v_now)
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BOOKING_CONFLICT'; END IF;
        UPDATE voltgrid.vehicle_ownerships SET valid_to = v_now WHERE ownership_id = v_old_ownership;
        INSERT INTO voltgrid.vehicle_ownerships (ownership_id,vehicle_id,user_id,valid_from,valid_to)
        VALUES (p_ownership,p_vehicle,p_new_user,v_now,NULL);
        SET v_ref = p_ownership;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'OWNERSHIP', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

CREATE PROCEDURE voltgrid.vg_publish_tariff(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_family INT UNSIGNED, IN p_version INT UNSIGNED,
    IN p_from DATETIME(6), IN p_to DATETIME(6), IN p_rate VARCHAR(32) CHARACTER SET ascii
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'TARIFF_PUBLISH';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_family INT UNSIGNED;
    DECLARE v_previous INT UNSIGNED;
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

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_family, p_version, p_from, p_to, p_rate) AS CHAR), 256));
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

        IF p_actor_type <> 'administrator' OR p_family IS NULL OR p_family = 0
           OR p_version IS NULL OR p_version = 0 OR p_from IS NULL OR (p_to IS NOT NULL AND p_to <= p_from)
           OR p_rate IS NULL OR NOT REGEXP_LIKE(p_rate,'^[0-9]{1,6}([.][0-9]{1,4})?$','c')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_TARIFF'; END IF;
        SELECT tariff_id INTO v_family FROM voltgrid.tariffs WHERE tariff_id = p_family FOR UPDATE;
        IF v_family IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARIFF_NOT_FOUND'; END IF;
        SET v_now = SYSDATE(6);
        IF p_from < v_now THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARIFF_BACKDATED'; END IF;
        SELECT tariff_version_id INTO v_previous FROM voltgrid.tariff_versions
         WHERE tariff_id = p_family AND effective_to IS NULL AND effective_from < p_from FOR UPDATE;
        IF EXISTS (SELECT 1 FROM voltgrid.tariff_versions
            WHERE tariff_id = p_family AND (v_previous IS NULL OR tariff_version_id <> v_previous)
              AND (p_to IS NULL OR effective_from < p_to) AND (effective_to IS NULL OR effective_to > p_from))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARIFF_OVERLAP'; END IF;
        IF v_previous IS NOT NULL THEN
            IF EXISTS (SELECT 1 FROM voltgrid.charging_sessions
                       WHERE tariff_version_id = v_previous AND started_at >= p_from)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARIFF_ALREADY_BOUND'; END IF;
            UPDATE voltgrid.tariff_versions SET effective_to = p_from WHERE tariff_version_id = v_previous;
        END IF;
        INSERT INTO voltgrid.tariff_versions
            (tariff_version_id,tariff_id,effective_from,effective_to,published_at,rate_cny_per_kwh)
        VALUES (p_version,p_family,p_from,p_to,v_now,CAST(p_rate AS DECIMAL(10,4)));
        SET v_ref = p_version;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'TARIFF_VERSION', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;
