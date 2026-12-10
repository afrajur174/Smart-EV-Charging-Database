DELIMITER $$

-- Select eligible evidence for one slot without reusing a reading.
CREATE PROCEDURE voltgrid.vg_pick_reading(
    IN p_session BIGINT UNSIGNED, IN p_meter VARBINARY(96), IN p_at DATETIME(6),
    IN p_cutoff DATETIME(6), IN p_selection JSON, OUT p_reading INT UNSIGNED
)
SQL SECURITY INVOKER
READS SQL DATA
BEGIN
    SET p_reading = NULL;
    SELECT r.reading_no INTO p_reading FROM voltgrid.session_energy_records r
     WHERE r.session_id = p_session AND r.segment_no IS NOT NULL AND r.observed_meter = p_meter
       AND r.observed_at BETWEEN p_at - INTERVAL 60 SECOND AND p_at + INTERVAL 60 SECOND
       AND r.received_at <= p_cutoff
       AND NOT EXISTS (SELECT 1 FROM JSON_TABLE(p_selection,'$[*]' COLUMNS (id INT PATH '$.id')) s
                       WHERE s.id = r.reading_no)
       AND NOT EXISTS (SELECT 1 FROM voltgrid.metering_anomalies a
                       WHERE a.session_id = r.session_id AND a.reading_no = r.reading_no AND a.disposition = 'rejected_evidence')
     ORDER BY ABS(TIMESTAMPDIFF(MICROSECOND,p_at,r.observed_at)),r.observed_at,r.event_token
     LIMIT 1;
END$$

CREATE PROCEDURE voltgrid.vg_assess_energy(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_session BIGINT UNSIGNED, IN p_mode VARCHAR(16)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'ENERGY_ASSESS';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_state VARCHAR(24);
    DECLARE v_meter VARBINARY(96);
    DECLARE v_port INT UNSIGNED;
    DECLARE v_start DATETIME(6);
    DECLARE v_end DATETIME(6);
    DECLARE v_now DATETIME(6);
    DECLARE v_slot DATETIME(6);
    DECLARE v_read INT UNSIGNED;
    DECLARE v_selection JSON;
    DECLARE v_revision INT UNSIGNED;
    DECLARE v_rating DECIMAL(8,3);
    DECLARE v_energy DECIMAL(18,3);
    DECLARE v_bad BOOLEAN;
    DECLARE v_review BOOLEAN DEFAULT FALSE;
    DECLARE v_issued BOOLEAN;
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

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_session, p_mode) AS CHAR), 256));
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

        IF p_mode IS NULL OR CAST(p_mode AS BINARY) NOT IN ('auto','manual') OR p_session IS NULL
           OR (p_mode = 'manual' AND p_actor_type <> 'administrator')
           OR (p_mode = 'auto' AND p_actor_type <> 'system')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_ASSESSMENT'; END IF;
        SELECT session_state,meter_identity,port_id,started_at,terminal_at
          INTO v_state,v_meter,v_port,v_start,v_end FROM voltgrid.charging_sessions
         WHERE session_id = p_session FOR UPDATE;
        IF v_state IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_FOUND'; END IF;
        IF v_state NOT IN ('completed','interrupted') OR v_end <= v_start
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_ASSESSABLE'; END IF;
        SET v_now = SYSDATE(6), v_selection = JSON_ARRAY();
        IF v_end > v_now THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_ASSESSABLE'; END IF;
        SELECT EXISTS(SELECT 1 FROM voltgrid.session_charges WHERE session_id = p_session) INTO v_issued;
        IF p_mode = 'auto' AND (v_now >= v_end + INTERVAL 24 HOUR OR v_issued)
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MANUAL_REVIEW_REQUIRED'; END IF;

        CALL voltgrid.vg_pick_reading(p_session,v_meter,v_start,v_now,v_selection,v_read);
        IF v_read IS NULL THEN
            CALL voltgrid.vg_meter_flag(p_session,NULL,'missing_start',v_start,1,'Missing separately identifiable start evidence');
            SET v_review = TRUE;
        ELSE
            SET v_selection = JSON_ARRAY_APPEND(v_selection,'$',JSON_OBJECT('id',v_read,'role','start'));
        END IF;
        CALL voltgrid.vg_pick_reading(p_session,v_meter,v_end,v_now,v_selection,v_read);
        IF v_read IS NULL THEN
            CALL voltgrid.vg_meter_flag(p_session,NULL,'missing_end',v_end,1,'Missing separately identifiable end evidence');
            SET v_review = TRUE;
        ELSE
            SET v_selection = JSON_ARRAY_APPEND(v_selection,'$',JSON_OBJECT('id',v_read,'role','end'));
        END IF;
        SET v_slot = v_start + INTERVAL 15 MINUTE;
        WHILE v_slot < v_end DO
            CALL voltgrid.vg_pick_reading(p_session,v_meter,v_slot,v_now,v_selection,v_read);
            IF v_read IS NULL THEN
                IF p_mode = 'auto' OR NOT EXISTS (SELECT 1 FROM voltgrid.metering_anomalies
                    WHERE session_id = p_session AND kind = 'missing_interior' AND expected_at = v_slot AND disposition = 'reconciled') THEN
                    CALL voltgrid.vg_meter_flag(p_session,NULL,'missing_interior',v_slot,1,'Missing cadence slot');
                    SET v_review = TRUE;
                END IF;
            ELSE
                SET v_selection = JSON_ARRAY_APPEND(v_selection,'$',JSON_OBJECT('id',v_read,'role','interior'));
            END IF;
            SET v_slot = v_slot + INTERVAL 15 MINUTE;
        END WHILE;
        SELECT rated_kw INTO v_rating FROM voltgrid.charging_ports WHERE port_id = v_port;
        SELECT COALESCE(SUM(IF(segment_no = prev_seg,k - prev_k,0)),0),
               COALESCE(MAX(CASE WHEN prev_t IS NULL THEN slot_role <> 'start'
                                  WHEN prev_t > t THEN 1
                                  WHEN segment_no = prev_seg THEN (prev_t = t OR k < prev_k OR
                                   ((k - prev_k - 0.002) * 3600000000 >
                                     1.05 * v_rating * TIMESTAMPDIFF(MICROSECOND,prev_t,t) AND p_mode = 'auto'))
                                  ELSE (segment_no <> prev_seg + 1 OR
                                      ABS(TIMESTAMPDIFF(MICROSECOND,prev_t,epoch_start)) > 60000000 OR
                                      ABS(TIMESTAMPDIFF(MICROSECOND,t,epoch_start)) > 60000000) END),0)
          INTO v_energy,v_bad FROM (
             SELECT r.observed_at AS t,r.cumulative_kwh AS k,r.segment_no,m.effective_from AS epoch_start,
                    j.slot_role,LAG(r.segment_no) OVER w AS prev_seg,LAG(r.observed_at) OVER w AS prev_t,
                    LAG(r.cumulative_kwh) OVER w AS prev_k
               FROM JSON_TABLE(v_selection,'$[*]' COLUMNS(id INT PATH '$.id',slot_role VARCHAR(24) PATH '$.role')) j
               JOIN voltgrid.session_energy_records r ON r.session_id = p_session AND r.reading_no = j.id
               JOIN voltgrid.meter_segments m USING (session_id,segment_no)
             WINDOW w AS (ORDER BY r.observed_at,r.segment_no,r.event_token)
          ) selected_rows;
        IF v_bad OR v_energy < 0 OR v_energy > 999999999.999
           OR EXISTS (SELECT 1 FROM JSON_TABLE(v_selection,'$[*]' COLUMNS (id INT PATH '$.id',slot_role VARCHAR(24) PATH '$.role')) j
               JOIN voltgrid.session_energy_records r ON r.session_id = p_session AND r.reading_no = j.id
               WHERE j.slot_role = 'end' AND EXISTS (SELECT 1 FROM JSON_TABLE(v_selection,'$[*]' COLUMNS (id INT PATH '$.id')) k
                  JOIN voltgrid.session_energy_records x ON x.session_id = p_session AND x.reading_no = k.id
                  WHERE x.observed_at > r.observed_at))
        THEN
            CALL voltgrid.vg_meter_flag(p_session,NULL,'historical_conflict',v_end,1,'Selected evidence has an invalid time, epoch, or delta');
            SET v_review = TRUE;
        END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.metering_anomalies WHERE session_id = p_session AND material = 1 AND disposition = 'open')
        THEN SET v_review = TRUE; END IF;
        SELECT COALESCE(MAX(revision),0)+1 INTO v_revision FROM voltgrid.session_energy_assessments WHERE session_id = p_session;
        IF NOT v_review AND NOT v_issued THEN
            UPDATE voltgrid.session_energy_assessments SET validation_state = 'superseded'
             WHERE session_id = p_session AND validation_state = 'accepted';
        END IF;
        INSERT INTO voltgrid.session_energy_assessments
           (session_id,revision,validation_state,evidence_cutoff,accepted_kwh,reviewed_at,reviewer_ref,method_code)
        VALUES (p_session,v_revision,IF(v_review,'under_review','accepted'),v_now,IF(v_review,NULL,v_energy),v_now,p_actor,
                IF(p_mode = 'manual','MANUAL_EVIDENCE','AUTO_EVIDENCE'));
        INSERT INTO voltgrid.assessment_readings (session_id,revision,reading_no,role)
        SELECT p_session,v_revision,id,slot_role FROM JSON_TABLE(v_selection,'$[*]'
            COLUMNS(id INT PATH '$.id',slot_role VARCHAR(24) PATH '$.role')) j;
        INSERT INTO voltgrid.assessment_anomalies (session_id,revision,anomaly_no,disposition_snapshot,material_snapshot)
        SELECT p_session,v_revision,anomaly_no,disposition,material FROM voltgrid.metering_anomalies WHERE session_id = p_session;
        IF v_review THEN SET v_code = 'ASSESSMENT_REVIEW_REQUIRED'; END IF;
        SET v_ref = CONCAT(p_session,'/',v_revision);
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'ASSESSMENT', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

CREATE PROCEDURE voltgrid.vg_issue_charge(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_session BIGINT UNSIGNED, IN p_revision INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'CHARGE_ISSUE';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_state VARCHAR(24);
    DECLARE v_tariff INT UNSIGNED;
    DECLARE v_end DATETIME(6);
    DECLARE v_now DATETIME(6);
    DECLARE v_assessed DATETIME(6);
    DECLARE v_method VARCHAR(32);
    DECLARE v_energy DECIMAL(12,3);
    DECLARE v_rate DECIMAL(10,4);
    DECLARE v_amount DECIMAL(22,2);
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

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_session, p_revision) AS CHAR), 256));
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

        IF p_session IS NULL OR p_revision IS NULL OR p_actor_type NOT IN ('administrator','system')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_ISSUANCE'; END IF;
        SELECT session_state,tariff_version_id,terminal_at INTO v_state,v_tariff,v_end
          FROM voltgrid.charging_sessions WHERE session_id = p_session FOR UPDATE;
        IF v_state IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_FOUND'; END IF;
        IF v_state NOT IN ('completed','interrupted') OR v_tariff IS NULL
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_BILLABLE'; END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.session_charges WHERE session_id = p_session)
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHARGE_ALREADY_ISSUED'; END IF;
        SELECT evidence_cutoff,method_code,accepted_kwh INTO v_assessed,v_method,v_energy
          FROM voltgrid.session_energy_assessments
         WHERE session_id = p_session AND revision = p_revision AND validation_state = 'accepted' FOR UPDATE;
        IF v_assessed IS NULL OR v_assessed < v_end OR v_energy IS NULL
           OR v_method NOT IN ('AUTO_EVIDENCE','MANUAL_EVIDENCE')
           OR (SELECT COUNT(*) FROM voltgrid.session_energy_assessments WHERE session_id = p_session AND validation_state = 'accepted') <> 1
           OR NOT EXISTS (SELECT 1 FROM voltgrid.assessment_readings WHERE session_id = p_session AND revision = p_revision AND role = 'start')
           OR NOT EXISTS (SELECT 1 FROM voltgrid.assessment_readings WHERE session_id = p_session AND revision = p_revision AND role = 'end')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ASSESSMENT_NOT_ELIGIBLE'; END IF;
        SET v_now = SYSDATE(6);
        IF v_now >= v_end + INTERVAL 24 HOUR AND (v_method <> 'MANUAL_EVIDENCE' OR p_actor_type <> 'administrator')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MANUAL_ISSUANCE_REQUIRED'; END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.metering_anomalies WHERE session_id = p_session AND material = 1 AND disposition = 'open')
           OR EXISTS (SELECT 1 FROM voltgrid.session_energy_records WHERE session_id = p_session AND received_at > v_assessed)
           OR EXISTS (SELECT 1 FROM voltgrid.session_energy_assessments WHERE session_id = p_session AND revision > p_revision AND validation_state = 'under_review')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ASSESSMENT_STALE'; END IF;
        SELECT rate_cny_per_kwh INTO v_rate FROM voltgrid.tariff_versions WHERE tariff_version_id = v_tariff;
        SET v_amount = ROUND(v_energy * v_rate,2);
        IF v_amount > 999999999999.99 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHARGE_OUT_OF_RANGE'; END IF;
        INSERT INTO voltgrid.session_charges
           (session_id,assessment_revision,billed_kwh,applied_rate,rounding_code,amount_cny,issued_at)
        VALUES (p_session,p_revision,v_energy,v_rate,'HALF_UP_2',v_amount,v_now);
        SET v_ref = p_session;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'CHARGE', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;
