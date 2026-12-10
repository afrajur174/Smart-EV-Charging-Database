DELIMITER $$

CREATE PROCEDURE voltgrid.vg_meter_flag(
    IN p_session BIGINT UNSIGNED, IN p_reading INT UNSIGNED,
    IN p_kind VARCHAR(24), IN p_expected DATETIME(6), IN p_material BOOLEAN,
    IN p_detail VARCHAR(256)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    DECLARE v_number INT UNSIGNED;
    IF @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM voltgrid.metering_anomalies
        WHERE session_id = p_session AND reading_no <=> p_reading AND kind = p_kind
          AND expected_at <=> p_expected AND disposition = 'open') THEN
        SELECT COALESCE(MAX(anomaly_no),0)+1 INTO v_number FROM voltgrid.metering_anomalies
         WHERE session_id = p_session;
        INSERT INTO voltgrid.metering_anomalies
           (session_id,anomaly_no,reading_no,kind,material,expected_at,detected_at,evidence)
        VALUES (p_session,v_number,p_reading,p_kind,p_material,p_expected,SYSDATE(6),p_detail);
    END IF;
END$$

CREATE PROCEDURE voltgrid.vg_meter(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_session BIGINT UNSIGNED, IN p_segment SMALLINT UNSIGNED,
    IN p_event VARBINARY(96), IN p_meter VARBINARY(96), IN p_observed DATETIME(6),
    IN p_register VARCHAR(32) CHARACTER SET ascii, IN p_evidence VARBINARY(96),
    IN p_anomaly INT UNSIGNED, IN p_disposition VARCHAR(24)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'METER';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_state VARCHAR(24);
    DECLARE v_bound VARBINARY(96);
    DECLARE v_start DATETIME(6);
    DECLARE v_end DATETIME(6);
    DECLARE v_now DATETIME(6);
    DECLARE v_segment SMALLINT UNSIGNED;
    DECLARE v_last_epoch DATETIME(6);
    DECLARE v_read INT UNSIGNED;
    DECLARE v_existing_segment SMALLINT UNSIGNED;
    DECLARE v_existing_at DATETIME(6);
    DECLARE v_existing_meter VARBINARY(96);
    DECLARE v_existing_register DECIMAL(16,3);
    DECLARE v_value DECIMAL(16,3);
    DECLARE v_rated DECIMAL(8,3);
    DECLARE v_conflict BOOLEAN DEFAULT FALSE;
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

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_session, p_segment, HEX(p_event), HEX(p_meter), p_observed, p_register, HEX(p_evidence), p_anomaly, p_disposition) AS CHAR), 256));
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

        IF p_actor_type NOT IN ('administrator','system') OR p_session IS NULL OR p_action IS NULL
           OR CAST(p_action AS BINARY) NOT IN ('segment','reading','review')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_METER_ACTION'; END IF;
        SELECT s.session_state,s.meter_identity,s.started_at,COALESCE(s.terminal_at,s.authorized_until)
          INTO v_state,v_bound,v_start,v_end FROM voltgrid.charging_sessions s
         WHERE s.session_id = p_session FOR UPDATE;
        IF v_state IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_FOUND'; END IF;
        IF v_state NOT IN ('charging','completed','interrupted')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_A_METERED_SESSION'; END IF;
        SET v_now = SYSDATE(6);
        IF p_action = 'segment' THEN
            IF p_observed IS NULL OR p_observed < v_start OR p_observed > LEAST(v_now,v_end)
               OR p_event IS NOT NULL OR p_meter IS NOT NULL OR p_register IS NOT NULL OR p_segment IS NOT NULL
               OR p_anomaly IS NOT NULL OR p_disposition IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_METER_SEGMENT'; END IF;
            SELECT COALESCE(MAX(segment_no),0)+1,MAX(effective_from) INTO v_segment,v_last_epoch
              FROM voltgrid.meter_segments WHERE session_id = p_session;
            IF (v_segment = 1 AND p_observed <> v_start)
               OR (v_segment > 1 AND (p_evidence IS NULL OR LENGTH(p_evidence) = 0 OR p_observed <= v_last_epoch))
               OR EXISTS (SELECT 1 FROM voltgrid.session_energy_records
                          WHERE session_id = p_session AND segment_no IS NOT NULL AND observed_at > p_observed)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_METER_SEGMENT'; END IF;
            INSERT INTO voltgrid.meter_segments (session_id,segment_no,effective_from,evidence_ref)
            VALUES (p_session,v_segment,p_observed,p_evidence);
            IF v_segment > 1 THEN
                CALL voltgrid.vg_meter_flag(p_session,NULL,'reset',p_observed,1,'Explicit reset evidence registered');
            END IF;
            SET v_ref = CONCAT(p_session,'/',v_segment);
        ELSEIF p_action = 'reading' THEN
            IF p_event IS NULL OR LENGTH(p_event) = 0 OR p_meter IS NULL OR LENGTH(p_meter) = 0
               OR p_observed IS NULL OR p_observed > v_now + INTERVAL 60 SECOND
               OR p_register IS NULL OR NOT REGEXP_LIKE(p_register,'^[0-9]{1,13}([.][0-9]{1,3})?$','c')
               OR REGEXP_LIKE(p_register,'[^0-9.]','c') OR p_evidence IS NOT NULL OR p_anomaly IS NOT NULL OR p_disposition IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_READING'; END IF;
            SET v_value = CAST(p_register AS DECIMAL(16,3)), v_segment = p_segment;
            IF NOT (p_meter <=> v_bound) THEN SET v_segment = NULL; END IF;
            IF v_segment IS NOT NULL AND NOT EXISTS (SELECT 1 FROM voltgrid.meter_segments m
               WHERE m.session_id = p_session AND m.segment_no = v_segment
                 AND p_observed >= m.effective_from - INTERVAL 60 SECOND
                 AND NOT EXISTS (SELECT 1 FROM voltgrid.meter_segments n WHERE n.session_id = m.session_id
                     AND n.segment_no = m.segment_no + 1 AND n.effective_from < p_observed))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_READING_SEGMENT'; END IF;
            SELECT reading_no,segment_no,observed_at,observed_meter,cumulative_kwh
              INTO v_read,v_existing_segment,v_existing_at,v_existing_meter,v_existing_register
              FROM voltgrid.session_energy_records WHERE session_id = p_session AND event_token = p_event;
            IF v_read IS NOT NULL THEN
                IF NOT (v_existing_segment <=> v_segment AND v_existing_at <=> p_observed
                        AND v_existing_meter <=> p_meter AND v_existing_register <=> v_value) THEN
                    CALL voltgrid.vg_meter_flag(p_session,v_read,'duplicate_conflict',p_observed,1,
                                                'Same event token carried a changed observation');
                    SET v_code = 'READING_CONFLICT';
                ELSE
                    SET v_code = 'READING_REPLAY';
                END IF;
            ELSE
                SELECT COALESCE(MAX(reading_no),0)+1 INTO v_read
                  FROM voltgrid.session_energy_records WHERE session_id = p_session;
                INSERT INTO voltgrid.session_energy_records
                   (session_id,reading_no,event_token,segment_no,observed_meter,observed_at,received_at,cumulative_kwh)
                VALUES (p_session,v_read,p_event,v_segment,p_meter,p_observed,v_now,v_value);
                IF NOT (p_meter <=> v_bound) THEN
                    CALL voltgrid.vg_meter_flag(p_session,v_read,'meter_mismatch',p_observed,1,'Unexpected stable meter');
                ELSEIF v_segment IS NULL OR p_observed < v_start - INTERVAL 60 SECOND OR p_observed > v_end + INTERVAL 60 SECOND THEN
                    CALL voltgrid.vg_meter_flag(p_session,v_read,'historical_conflict',p_observed,1,'Observation outside supported evidence window or epoch');
                END IF;
                IF (v_state <> 'charging' AND v_now >= v_end + INTERVAL 24 HOUR)
                   OR EXISTS (SELECT 1 FROM voltgrid.session_charges WHERE session_id = p_session) THEN
                    CALL voltgrid.vg_meter_flag(p_session,v_read,'late_reading',p_observed,1,'Observation arrived after settlement cutoff or issuance');
                END IF;
                IF v_segment IS NOT NULL THEN
                    SELECT p.rated_kw INTO v_rated FROM voltgrid.charging_sessions s
                      JOIN voltgrid.charging_ports p USING (port_id) WHERE s.session_id = p_session;
                    SELECT EXISTS (SELECT 1 FROM (
                        SELECT observed_at AS t,cumulative_kwh AS k,
                               LAG(observed_at) OVER ordered AS prev_t,LAG(cumulative_kwh) OVER ordered AS prev_k,
                               reading_no AS id,LAG(reading_no) OVER ordered AS prev_id
                          FROM voltgrid.session_energy_records
                         WHERE session_id = p_session AND segment_no = v_segment AND observed_meter = v_bound
                        WINDOW ordered AS (ORDER BY observed_at,event_token)
                    ) d WHERE (id = v_read OR prev_id = v_read) AND prev_t IS NOT NULL AND (t <= prev_t OR k < prev_k))
                    INTO v_conflict;
                    IF v_conflict THEN
                        CALL voltgrid.vg_meter_flag(p_session,v_read,'negative_delta',p_observed,1,'Nonpositive interval or decreasing within-epoch register');
                    END IF;
                    SELECT EXISTS (SELECT 1 FROM (
                        SELECT observed_at AS t,cumulative_kwh AS k,
                               LAG(observed_at) OVER ordered AS prev_t,LAG(cumulative_kwh) OVER ordered AS prev_k,
                               reading_no AS id,LAG(reading_no) OVER ordered AS prev_id
                          FROM voltgrid.session_energy_records
                         WHERE session_id = p_session AND segment_no = v_segment AND observed_meter = v_bound
                        WINDOW ordered AS (ORDER BY observed_at,event_token)
                    ) d WHERE (id = v_read OR prev_id = v_read) AND t > prev_t AND k >= prev_k
                         AND (k - prev_k - 0.002) * 3600000000 > 1.05 * v_rated * TIMESTAMPDIFF(MICROSECOND,prev_t,t))
                    INTO v_conflict;
                    IF v_conflict THEN
                        CALL voltgrid.vg_meter_flag(p_session,v_read,'power_limit',p_observed,1,'Delta exceeds simulation review envelope');
                    END IF;
                END IF;
            END IF;
            SET v_ref = CONCAT(p_session,'/',v_read);
        ELSE
            IF p_actor_type <> 'administrator' OR p_anomaly IS NULL OR p_disposition IS NULL
               OR CAST(p_disposition AS BINARY) NOT IN ('accepted_evidence','rejected_evidence','reconciled')
               OR p_evidence IS NULL OR LENGTH(p_evidence) = 0 OR p_segment IS NOT NULL OR p_event IS NOT NULL
               OR p_meter IS NOT NULL OR p_observed IS NOT NULL OR p_register IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_METER_REVIEW'; END IF;
            UPDATE voltgrid.metering_anomalies SET disposition = p_disposition
             WHERE session_id = p_session AND anomaly_no = p_anomaly AND disposition = 'open';
            IF ROW_COUNT() <> 1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ANOMALY_NOT_OPEN'; END IF;
            CALL voltgrid.vg_audit(p_actor_type,p_actor,'METER_ANOMALY',CONCAT(p_session,'/',p_anomaly),
                                  'METER_DISPOSITION',p_key,CONCAT(UPPER(p_disposition),' REF:',HEX(p_evidence)),v_now);
            SET v_ref = CONCAT(p_session,'/',p_anomaly);
        END IF;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'METER_EVIDENCE', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;
