DELIMITER $$

-- A claim is private to its owning transaction. A committed receipt is immutable.
-- Match operation_code so a locking lookup can use both primary key columns.
CREATE PROCEDURE voltgrid.vg_claim(
    IN p_operation VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin, IN p_key VARBINARY(96), IN p_digest BINARY(32),
    OUT p_code VARCHAR(32), OUT p_ref VARBINARY(96), OUT p_at DATETIME(6)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    DECLARE v_digest BINARY(32);
    IF @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;
    INSERT INTO voltgrid.operation_requests
        (operation_code, request_key, input_digest, result_code, decided_at)
    VALUES (p_operation, p_key, p_digest, 'IN_FLIGHT', SYSDATE(6))
    ON DUPLICATE KEY UPDATE decided_at = decided_at;

    SELECT input_digest, result_code, result_ref, decided_at
      INTO v_digest, p_code, p_ref, p_at
      FROM voltgrid.operation_requests
     WHERE operation_code = p_operation AND request_key = p_key
     FOR UPDATE;
    IF NOT (v_digest <=> p_digest) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REQUEST_CONFLICT';
    END IF;
END$$

-- The caller alone owns COMMIT and ROLLBACK.
CREATE PROCEDURE voltgrid.vg_audit(
    IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_target_type VARCHAR(32), IN p_ref VARBINARY(96),
    IN p_operation VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin, IN p_key VARBINARY(96), IN p_detail VARCHAR(256),
    IN p_event DATETIME(6)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    IF @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;
    INSERT INTO voltgrid.audit_logs
        (audit_id, actor_type, actor_ref, actor_label, target_type, target_ref,
         action_code, event_at, recorded_at, correlation_key, detail)
    VALUES (UUID_SHORT(), p_actor_type, p_actor, p_actor_type, p_target_type, p_ref,
            p_operation, p_event, SYSDATE(6), p_key, p_detail);
END$$

DELIMITER ;
