DELIMITER $$

CREATE PROCEDURE voltgrid.vg_payment(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_charge BIGINT UNSIGNED,
    IN p_payment BIGINT UNSIGNED, IN p_method INT UNSIGNED,
    IN p_amount VARCHAR(32) CHARACTER SET ascii, IN p_outcome VARCHAR(24)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'PAYMENT';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_charge DECIMAL(14,2);
    DECLARE v_amount DECIMAL(14,2);
    DECLARE v_state VARCHAR(24);
    DECLARE v_requested DATETIME(6);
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

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_charge, p_payment, p_method, p_amount, p_outcome) AS CHAR), 256));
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

        IF p_actor_type NOT IN ('administrator','system') OR p_charge IS NULL
           OR p_action IS NULL OR CAST(p_action AS BINARY) NOT IN ('request','reconcile','resolve')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_PAYMENT'; END IF;
        SELECT amount_cny INTO v_charge FROM voltgrid.session_charges WHERE session_id = p_charge FOR UPDATE;
        IF v_charge IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHARGE_NOT_FOUND'; END IF;
        IF v_charge = 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ZERO_CHARGE'; END IF;
        SET v_now = SYSDATE(6);
        IF p_action = 'request' THEN
            IF p_payment IS NOT NULL OR p_method IS NULL OR p_outcome IS NOT NULL OR p_amount IS NULL
               OR NOT REGEXP_LIKE(p_amount,'^[0-9]{1,12}([.][0-9]{1,2})?$','c')
               OR REGEXP_LIKE(p_amount,'[^0-9.]','c')
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_PAYMENT'; END IF;
            IF CAST(p_amount AS DECIMAL(14,2)) <> v_charge
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AMOUNT_MISMATCH'; END IF;
            IF NOT EXISTS (SELECT 1 FROM voltgrid.payment_methods WHERE method_id = p_method AND enabled = 1)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'METHOD_UNAVAILABLE'; END IF;
            IF EXISTS (SELECT 1 FROM voltgrid.payments
                       WHERE charge_session_id = p_charge AND payment_state IN ('pending','reconciliation_required','succeeded'))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CAPTURE_ALREADY_CLAIMED'; END IF;
            SET v_ref = UUID_SHORT();
            INSERT INTO voltgrid.payments
               (payment_id,charge_session_id,method_id,attempt_key,requested_amount,payment_state,requested_at)
            VALUES (CAST(v_ref AS UNSIGNED),p_charge,p_method,p_key,v_charge,'pending',v_now);
        ELSE
            IF p_payment IS NULL OR p_method IS NOT NULL OR p_amount IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_PAYMENT'; END IF;
            SELECT payment_state,requested_at,requested_amount INTO v_state,v_requested,v_amount
              FROM voltgrid.payments WHERE payment_id = p_payment AND charge_session_id = p_charge FOR UPDATE;
            IF v_state IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PAYMENT_NOT_FOUND'; END IF;
            IF v_amount <> v_charge THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AMOUNT_MISMATCH'; END IF;
            IF p_action = 'reconcile' THEN
                IF p_outcome IS NOT NULL OR v_state <> 'pending' OR v_now < v_requested + INTERVAL 30 MINUTE
                THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_RECONCILIATION'; END IF;
                UPDATE voltgrid.payments SET payment_state = 'reconciliation_required', outcome_code = 'UNCERTAIN'
                 WHERE payment_id = p_payment;
            ELSE
                IF p_outcome IS NULL OR CAST(p_outcome AS BINARY) NOT IN ('succeeded','failed','canceled')
                   OR v_state NOT IN ('pending','reconciliation_required')
                THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_PAYMENT_OUTCOME'; END IF;
                IF (v_state = 'reconciliation_required' OR v_now >= v_requested + INTERVAL 30 MINUTE)
                   AND p_actor_type <> 'administrator'
                THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RECONCILIATION_REQUIRED'; END IF;
                UPDATE voltgrid.payments
                   SET payment_state = p_outcome, resolved_at = v_now, outcome_code = CONCAT('CONFIRMED_',UPPER(p_outcome))
                 WHERE payment_id = p_payment;
            END IF;
            SET v_ref = p_payment;
        END IF;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'PAYMENT', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

CREATE PROCEDURE voltgrid.vg_refund(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_payment BIGINT UNSIGNED, IN p_refund BIGINT UNSIGNED,
    IN p_amount VARCHAR(32) CHARACTER SET ascii, IN p_reason VARCHAR(32) CHARACTER SET ascii,
    IN p_outcome VARCHAR(24)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'REFUND';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_charge BIGINT UNSIGNED;
    DECLARE v_locked_charge BIGINT UNSIGNED;
    DECLARE v_captured DECIMAL(14,2);
    DECLARE v_used DECIMAL(24,2);
    DECLARE v_amount DECIMAL(14,2);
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

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_payment, p_refund, p_amount, p_reason, p_outcome) AS CHAR), 256));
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

        IF p_actor_type NOT IN ('administrator','system') OR p_payment IS NULL
           OR p_action IS NULL OR CAST(p_action AS BINARY) NOT IN ('request','resolve')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_REFUND'; END IF;
        SELECT charge_session_id INTO v_charge FROM voltgrid.payments WHERE payment_id = p_payment;
        IF v_charge IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PAYMENT_NOT_FOUND'; END IF;
        SELECT session_id INTO v_locked_charge FROM voltgrid.session_charges WHERE session_id = v_charge FOR UPDATE;
        SELECT requested_amount INTO v_captured FROM voltgrid.payments
         WHERE payment_id = p_payment AND charge_session_id = v_locked_charge AND payment_state = 'succeeded' FOR UPDATE;
        IF v_captured IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PAYMENT_NOT_CAPTURED'; END IF;
        SET v_now = SYSDATE(6);
        IF p_action = 'request' THEN
            IF p_refund IS NOT NULL OR p_outcome IS NOT NULL OR p_amount IS NULL
               OR NOT REGEXP_LIKE(p_amount,'^[0-9]{1,12}([.][0-9]{1,2})?$','c')
               OR REGEXP_LIKE(p_amount,'[^0-9.]','c') OR p_reason IS NULL OR LENGTH(p_reason) = 0
               OR REGEXP_LIKE(p_reason,'[^A-Z0-9_]','c')
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_REFUND'; END IF;
            SET v_amount = CAST(p_amount AS DECIMAL(14,2));
            IF v_amount <= 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_REFUND'; END IF;
            SELECT COALESCE(SUM(amount_cny),0) INTO v_used FROM voltgrid.refunds
             WHERE payment_id = p_payment AND refund_state IN ('pending','succeeded');
            IF v_used + v_amount > v_captured
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFUND_LIMIT'; END IF;
            SET v_ref = UUID_SHORT();
            INSERT INTO voltgrid.refunds (refund_id,payment_id,refund_key,amount_cny,refund_state,requested_at,reason)
            VALUES (CAST(v_ref AS UNSIGNED),p_payment,p_key,v_amount,'pending',v_now,p_reason);
        ELSE
            IF p_refund IS NULL OR p_amount IS NOT NULL OR p_reason IS NOT NULL
               OR p_outcome IS NULL OR CAST(p_outcome AS BINARY) NOT IN ('succeeded','failed','canceled')
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_REFUND_OUTCOME'; END IF;
            SELECT refund_state INTO v_state FROM voltgrid.refunds
             WHERE refund_id = p_refund AND payment_id = p_payment FOR UPDATE;
            IF v_state IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFUND_NOT_FOUND'; END IF;
            IF v_state <> 'pending' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_REFUND_OUTCOME'; END IF;
            UPDATE voltgrid.refunds SET refund_state = p_outcome, resolved_at = v_now WHERE refund_id = p_refund;
            SET v_ref = p_refund;
        END IF;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'REFUND', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;
