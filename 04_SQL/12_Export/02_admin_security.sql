-- Fresh, separately authorized VoltGrid restore target only.
USE voltgrid;
SET SESSION time_zone = '+00:00';
SET SESSION sql_mode = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- Source 04_SQL/07_Security/010_create_locked_principals.sql
-- Requires explicit approval. Keep all accounts locked until their reviewed activation.
CREATE ROLE 'vg55_r_admin'@'%',
            'vg55_r_ops'@'%',
            'vg55_r_finance'@'%',
            'vg55_r_customer'@'%',
            'vg55_r_technician'@'%',
            'vg55_r_analyst'@'%',
            'vg55_r_auditor'@'%';

CREATE USER 'vg55_owner'@'localhost' ACCOUNT LOCK;
CREATE USER 'vg55_admin'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_ops'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_finance'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_customer'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_technician'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_analyst'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_auditor'@'localhost' REQUIRE SSL ACCOUNT LOCK;


-- Source 04_SQL/07_Security/020_grant_definer_dependencies.sql
-- Direct privileges of the locked object owner only. No schema-wide DML, DELETE,
-- account privileges, grant option, or base-table access for any login role.
-- UPDATE on the guard-only master tables enables existing SELECT ... FOR UPDATE.
GRANT INSERT ON voltgrid.assessment_anomalies TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT ON voltgrid.assessment_readings TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, TRIGGER ON voltgrid.audit_logs TO 'vg55_owner'@'localhost';
GRANT SELECT, UPDATE ON voltgrid.charging_ports TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.charging_sessions TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.fault_blocks TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.fault_events TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.maintenance_tasks TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT ON voltgrid.meter_segments TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.metering_anomalies TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE, TRIGGER ON voltgrid.operation_requests TO 'vg55_owner'@'localhost';
GRANT SELECT ON voltgrid.payment_methods TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.payments TO 'vg55_owner'@'localhost';
GRANT SELECT ON voltgrid.port_status_history TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.refunds TO 'vg55_owner'@'localhost';
GRANT SELECT ON voltgrid.regions TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.reservations TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE, TRIGGER ON voltgrid.session_charges TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.session_energy_assessments TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, TRIGGER ON voltgrid.session_energy_records TO 'vg55_owner'@'localhost';
GRANT SELECT ON voltgrid.station_status_history TO 'vg55_owner'@'localhost';
GRANT SELECT, UPDATE ON voltgrid.stations TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE, TRIGGER ON voltgrid.tariff_versions TO 'vg55_owner'@'localhost';
GRANT SELECT, UPDATE ON voltgrid.tariffs TO 'vg55_owner'@'localhost';
GRANT SELECT, UPDATE ON voltgrid.technicians TO 'vg55_owner'@'localhost';
GRANT SELECT, UPDATE ON voltgrid.users TO 'vg55_owner'@'localhost';
GRANT SELECT ON voltgrid.vehicle_model_connectors TO 'vg55_owner'@'localhost';
GRANT SELECT, INSERT, UPDATE ON voltgrid.vehicle_ownerships TO 'vg55_owner'@'localhost';
GRANT SELECT, UPDATE ON voltgrid.vehicles TO 'vg55_owner'@'localhost';

-- Execution of the unchanged Phase 5.4 routines under the gateway's definer context.
GRANT EXECUTE ON PROCEDURE voltgrid.vg_assess_energy TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_audit TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_charging TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_charging_limit TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_check_admission TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_claim TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_deactivate_customer TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_fault TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_issue_charge TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_lock_scope TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_lock_target TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_lock_target_vehicles TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_maintenance TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_meter TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_meter_flag TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_payment TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_pick_reading TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_publish_tariff TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_refund TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_reservation TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_return_to_service TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg_transfer_ownership TO 'vg55_owner'@'localhost';


-- Source 04_SQL/07_Security/030_create_runtime_gateways.sql
-- Install only as an authorized administrator after the locked definer exists.
DELIMITER $$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_require_login(
    IN p_first VARCHAR(32), IN p_second VARCHAR(32), OUT p_login VARCHAR(32)
)
SQL SECURITY DEFINER
NO SQL
BEGIN
    DECLARE v_session_login VARCHAR(128);
    SET v_session_login = USER();
    IF @@SESSION.proxy_user IS NOT NULL
       OR BINARY SUBSTRING_INDEX(v_session_login,'@',-1) NOT IN ('localhost','127.0.0.1','::1')
       OR BINARY SUBSTRING_INDEX(v_session_login,'@',1) NOT IN (BINARY p_first,BINARY p_second) THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51010, MESSAGE_TEXT = 'VG_RUNTIME_IDENTITY';
    END IF;
    IF @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.unique_checks <> 1
       OR @@SESSION.autocommit <> 1
       OR @@SESSION.time_zone <> '+00:00'
       OR @@SESSION.sql_select_limit <> 18446744073709551615
       OR @@SESSION.binlog_format <> 'ROW' THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51013, MESSAGE_TEXT = 'VG_RUNTIME_SESSION';
    END IF;
    SET p_login = SUBSTRING_INDEX(v_session_login,'@',1);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_resolve_customer(OUT p_customer INT UNSIGNED)
SQL SECURITY DEFINER
READS SQL DATA
BEGIN
    DECLARE v_login VARCHAR(32);
    CALL voltgrid.vg55_require_login('vg55_customer','',v_login);
    SELECT user_id INTO p_customer FROM voltgrid.users WHERE user_code = 'VG55_CUSTOMER';
    IF p_customer IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51010, MESSAGE_TEXT = 'VG_RUNTIME_IDENTITY';
    END IF;
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_customer_booking(
    IN raw_p_key LONGBLOB, IN raw_p_action LONGBLOB, IN raw_p_reservation LONGBLOB,
IN raw_p_port LONGBLOB, IN raw_p_ownership LONGBLOB, IN raw_p_from LONGBLOB, IN raw_p_to LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_action VARCHAR(24);
    DECLARE p_reservation BIGINT UNSIGNED;
    DECLARE p_port INT UNSIGNED;
    DECLARE p_ownership INT UNSIGNED;
    DECLARE p_from DATETIME(6);
    DECLARE p_to DATETIME(6);
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    DECLARE v_customer INT UNSIGNED;
    CALL voltgrid.vg55_require_login('vg55_customer','',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_action IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_action) > 24 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_action <=> CAST(CONVERT(raw_p_action USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_action = raw_p_action;
    END IF;
    IF raw_p_reservation IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_reservation) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_reservation USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_reservation AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_reservation = CAST(raw_p_reservation AS UNSIGNED);
    END IF;
    IF raw_p_port IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_port) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_port USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_port AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_port = CAST(raw_p_port AS UNSIGNED);
    END IF;
    IF raw_p_ownership IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_ownership) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_ownership USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_ownership AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_ownership = CAST(raw_p_ownership AS UNSIGNED);
    END IF;
    IF raw_p_from IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_from) NOT BETWEEN 19 AND 26
           OR REGEXP_LIKE(CONVERT(raw_p_from USING ascii), '[^0-9 :.-]', 'c')
           OR NOT REGEXP_LIKE(CONVERT(raw_p_from USING ascii),
               '^[1-9][0-9]{3}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01]) ([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]([.][0-9]{1,6})?$', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(SUBSTRING(raw_p_from,9,2) AS UNSIGNED) >
           DAY(LAST_DAY(CONCAT(SUBSTRING(raw_p_from,1,7),'-01'))) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_from = CAST(raw_p_from AS DATETIME(6));
    END IF;
    IF raw_p_to IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_to) NOT BETWEEN 19 AND 26
           OR REGEXP_LIKE(CONVERT(raw_p_to USING ascii), '[^0-9 :.-]', 'c')
           OR NOT REGEXP_LIKE(CONVERT(raw_p_to USING ascii),
               '^[1-9][0-9]{3}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01]) ([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]([.][0-9]{1,6})?$', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(SUBSTRING(raw_p_to,9,2) AS UNSIGNED) >
           DAY(LAST_DAY(CONCAT(SUBSTRING(raw_p_to,1,7),'-01'))) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_to = CAST(raw_p_to AS DATETIME(6));
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    CALL voltgrid.vg55_resolve_customer(v_customer);
    IF p_action IS NULL OR BINARY p_action NOT IN ('confirm','cancel') THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    IF (p_action = 'confirm' AND NOT EXISTS (SELECT 1 FROM voltgrid.vehicle_ownerships
         WHERE ownership_id = p_ownership AND user_id = v_customer))
       OR (p_action = 'cancel' AND NOT EXISTS (SELECT 1 FROM voltgrid.reservations r
            JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
            WHERE r.reservation_id = p_reservation AND o.user_id = v_customer)) THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51011, MESSAGE_TEXT = 'VG_RUNTIME_SCOPE';
    END IF;
    CALL voltgrid.vg_reservation(v_key,'customer',CAST(v_customer AS CHAR),p_action,p_reservation,p_port,p_ownership,p_from,p_to);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_customer_charging(
    IN raw_p_key LONGBLOB, IN raw_p_action LONGBLOB, IN raw_p_session LONGBLOB,
IN raw_p_port LONGBLOB, IN raw_p_ownership LONGBLOB, IN raw_p_reservation LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_action VARCHAR(24);
    DECLARE p_session BIGINT UNSIGNED;
    DECLARE p_port INT UNSIGNED;
    DECLARE p_ownership INT UNSIGNED;
    DECLARE p_reservation BIGINT UNSIGNED;
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    DECLARE v_customer INT UNSIGNED;
    CALL voltgrid.vg55_require_login('vg55_customer','',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_action IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_action) > 24 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_action <=> CAST(CONVERT(raw_p_action USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_action = raw_p_action;
    END IF;
    IF raw_p_session IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_session) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_session USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_session AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_session = CAST(raw_p_session AS UNSIGNED);
    END IF;
    IF raw_p_port IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_port) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_port USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_port AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_port = CAST(raw_p_port AS UNSIGNED);
    END IF;
    IF raw_p_ownership IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_ownership) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_ownership USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_ownership AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_ownership = CAST(raw_p_ownership AS UNSIGNED);
    END IF;
    IF raw_p_reservation IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_reservation) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_reservation USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_reservation AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_reservation = CAST(raw_p_reservation AS UNSIGNED);
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    CALL voltgrid.vg55_resolve_customer(v_customer);
    IF p_action IS NULL OR BINARY p_action NOT IN ('initiate','complete') THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    IF (p_action = 'initiate' AND (NOT EXISTS (SELECT 1 FROM voltgrid.vehicle_ownerships
            WHERE ownership_id = p_ownership AND user_id = v_customer)
         OR (p_reservation IS NOT NULL AND NOT EXISTS (SELECT 1 FROM voltgrid.reservations
             WHERE reservation_id = p_reservation AND ownership_id = p_ownership))))
       OR (p_action = 'complete' AND NOT EXISTS (SELECT 1 FROM voltgrid.charging_sessions s
            JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
            WHERE s.session_id = p_session AND o.user_id = v_customer)) THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51011, MESSAGE_TEXT = 'VG_RUNTIME_SCOPE';
    END IF;
    CALL voltgrid.vg_charging(v_key,'customer',CAST(v_customer AS CHAR),p_action,p_session,p_port,p_ownership,p_reservation,NULL,NULL);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_ops_charging(
    IN raw_p_key LONGBLOB, IN raw_p_action LONGBLOB, IN raw_p_session LONGBLOB,
IN raw_p_reservation LONGBLOB, IN raw_p_initiation_key LONGBLOB, IN raw_p_meter LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_action VARCHAR(24);
    DECLARE p_session BIGINT UNSIGNED;
    DECLARE p_reservation BIGINT UNSIGNED;
    DECLARE p_initiation_key VARBINARY(64);
    DECLARE p_meter VARBINARY(96);
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_ops','',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_action IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_action) > 24 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_action <=> CAST(CONVERT(raw_p_action USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_action = raw_p_action;
    END IF;
    IF raw_p_session IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_session) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_session USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_session AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_session = CAST(raw_p_session AS UNSIGNED);
    END IF;
    IF raw_p_reservation IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_reservation) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_reservation USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_reservation AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_reservation = CAST(raw_p_reservation AS UNSIGNED);
    END IF;
    IF raw_p_initiation_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_initiation_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_initiation_key = raw_p_initiation_key;
    END IF;
    IF raw_p_meter IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_meter) > 96 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_meter = raw_p_meter;
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    IF p_action IS NULL OR BINARY p_action NOT IN ('start','fail','timeout','complete','interrupt') THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    CALL voltgrid.vg_charging(v_key,'system',CONCAT('DB:',v_login),p_action,p_session,NULL,NULL,p_reservation,CONCAT('vg55_customer/',p_initiation_key),p_meter);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_ops_expire(
    IN raw_p_key LONGBLOB, IN raw_p_reservation LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_reservation BIGINT UNSIGNED;
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_ops','',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_reservation IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_reservation) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_reservation USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_reservation AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_reservation = CAST(raw_p_reservation AS UNSIGNED);
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    CALL voltgrid.vg_reservation(v_key,'system',CONCAT('DB:',v_login),'expire',p_reservation,NULL,NULL,NULL,NULL);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_ops_meter(
    IN raw_p_key LONGBLOB, IN raw_p_action LONGBLOB, IN raw_p_session LONGBLOB, IN raw_p_segment LONGBLOB,
IN raw_p_event LONGBLOB, IN raw_p_meter LONGBLOB, IN raw_p_observed LONGBLOB,
IN raw_p_register LONGBLOB, IN raw_p_evidence LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_action VARCHAR(24);
    DECLARE p_session BIGINT UNSIGNED;
    DECLARE p_segment SMALLINT UNSIGNED;
    DECLARE p_event VARBINARY(96);
    DECLARE p_meter VARBINARY(96);
    DECLARE p_observed DATETIME(6);
    DECLARE p_register VARCHAR(32) CHARACTER SET ascii;
    DECLARE p_evidence VARBINARY(96);
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_ops','',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_action IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_action) > 24 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_action <=> CAST(CONVERT(raw_p_action USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_action = raw_p_action;
    END IF;
    IF raw_p_session IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_session) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_session USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_session AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_session = CAST(raw_p_session AS UNSIGNED);
    END IF;
    IF raw_p_segment IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_segment) NOT BETWEEN 1 AND 5
           OR REGEXP_LIKE(CONVERT(raw_p_segment USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_segment AS DECIMAL(5,0)) > 65535 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_segment = CAST(raw_p_segment AS UNSIGNED);
    END IF;
    IF raw_p_event IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_event) > 96 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_event = raw_p_event;
    END IF;
    IF raw_p_meter IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_meter) > 96 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_meter = raw_p_meter;
    END IF;
    IF raw_p_observed IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_observed) NOT BETWEEN 19 AND 26
           OR REGEXP_LIKE(CONVERT(raw_p_observed USING ascii), '[^0-9 :.-]', 'c')
           OR NOT REGEXP_LIKE(CONVERT(raw_p_observed USING ascii),
               '^[1-9][0-9]{3}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01]) ([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]([.][0-9]{1,6})?$', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(SUBSTRING(raw_p_observed,9,2) AS UNSIGNED) >
           DAY(LAST_DAY(CONCAT(SUBSTRING(raw_p_observed,1,7),'-01'))) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_observed = CAST(raw_p_observed AS DATETIME(6));
    END IF;
    IF raw_p_register IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_register) > 32 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_register <=> CAST(CONVERT(raw_p_register USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_register = raw_p_register;
    END IF;
    IF raw_p_evidence IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_evidence) > 96 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_evidence = raw_p_evidence;
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    IF p_action IS NULL OR BINARY p_action NOT IN ('segment','reading') THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    CALL voltgrid.vg_meter(v_key,'system',CONCAT('DB:',v_login),p_action,p_session,p_segment,p_event,p_meter,p_observed,p_register,p_evidence,NULL,NULL);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_ops_fault(
    IN raw_p_key LONGBLOB, IN raw_p_action LONGBLOB, IN raw_p_fault LONGBLOB,
IN raw_p_station LONGBLOB, IN raw_p_port LONGBLOB, IN raw_p_class LONGBLOB,
IN raw_p_occurred LONGBLOB, IN raw_p_evidence LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_action VARCHAR(24);
    DECLARE p_fault BIGINT UNSIGNED;
    DECLARE p_station INT UNSIGNED;
    DECLARE p_port INT UNSIGNED;
    DECLARE p_class VARCHAR(24);
    DECLARE p_occurred DATETIME(6);
    DECLARE p_evidence VARCHAR(96) CHARACTER SET ascii;
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_ops','',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_action IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_action) > 24 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_action <=> CAST(CONVERT(raw_p_action USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_action = raw_p_action;
    END IF;
    IF raw_p_fault IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_fault) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_fault USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_fault AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_fault = CAST(raw_p_fault AS UNSIGNED);
    END IF;
    IF raw_p_station IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_station) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_station USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_station AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_station = CAST(raw_p_station AS UNSIGNED);
    END IF;
    IF raw_p_port IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_port) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_port USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_port AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_port = CAST(raw_p_port AS UNSIGNED);
    END IF;
    IF raw_p_class IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_class) > 24 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_class <=> CAST(CONVERT(raw_p_class USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_class = raw_p_class;
    END IF;
    IF raw_p_occurred IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_occurred) NOT BETWEEN 19 AND 26
           OR REGEXP_LIKE(CONVERT(raw_p_occurred USING ascii), '[^0-9 :.-]', 'c')
           OR NOT REGEXP_LIKE(CONVERT(raw_p_occurred USING ascii),
               '^[1-9][0-9]{3}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01]) ([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]([.][0-9]{1,6})?$', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(SUBSTRING(raw_p_occurred,9,2) AS UNSIGNED) >
           DAY(LAST_DAY(CONCAT(SUBSTRING(raw_p_occurred,1,7),'-01'))) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_occurred = CAST(raw_p_occurred AS DATETIME(6));
    END IF;
    IF raw_p_evidence IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_evidence) > 96 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_evidence <=> CAST(CONVERT(raw_p_evidence USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_evidence = raw_p_evidence;
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    CALL voltgrid.vg_fault(v_key,'system',CONCAT('DB:',v_login),p_action,p_fault,p_station,p_port,p_class,p_occurred,p_evidence);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_assess_energy(
    IN raw_p_key LONGBLOB, IN raw_p_session LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_session BIGINT UNSIGNED;
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_admin','vg55_ops',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_session IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_session) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_session USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_session AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_session = CAST(raw_p_session AS UNSIGNED);
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    CALL voltgrid.vg_assess_energy(v_key,IF(v_login='vg55_admin','administrator','system'),CONCAT('DB:',v_login),p_session,IF(v_login='vg55_admin','manual','auto'));
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_issue_charge(
    IN raw_p_key LONGBLOB, IN raw_p_session LONGBLOB, IN raw_p_revision LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_session BIGINT UNSIGNED;
    DECLARE p_revision INT UNSIGNED;
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_admin','vg55_ops',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_session IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_session) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_session USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_session AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_session = CAST(raw_p_session AS UNSIGNED);
    END IF;
    IF raw_p_revision IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_revision) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_revision USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_revision AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_revision = CAST(raw_p_revision AS UNSIGNED);
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    CALL voltgrid.vg_issue_charge(v_key,IF(v_login='vg55_admin','administrator','system'),CONCAT('DB:',v_login),p_session,p_revision);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_payment(
    IN raw_p_key LONGBLOB, IN raw_p_action LONGBLOB, IN raw_p_charge LONGBLOB,
IN raw_p_payment LONGBLOB, IN raw_p_method LONGBLOB,
IN raw_p_amount LONGBLOB, IN raw_p_outcome LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_action VARCHAR(24);
    DECLARE p_charge BIGINT UNSIGNED;
    DECLARE p_payment BIGINT UNSIGNED;
    DECLARE p_method INT UNSIGNED;
    DECLARE p_amount VARCHAR(32) CHARACTER SET ascii;
    DECLARE p_outcome VARCHAR(24);
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_admin','vg55_finance',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_action IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_action) > 24 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_action <=> CAST(CONVERT(raw_p_action USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_action = raw_p_action;
    END IF;
    IF raw_p_charge IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_charge) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_charge USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_charge AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_charge = CAST(raw_p_charge AS UNSIGNED);
    END IF;
    IF raw_p_payment IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_payment) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_payment USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_payment AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_payment = CAST(raw_p_payment AS UNSIGNED);
    END IF;
    IF raw_p_method IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_method) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_method USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_method AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_method = CAST(raw_p_method AS UNSIGNED);
    END IF;
    IF raw_p_amount IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_amount) > 32 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_amount <=> CAST(CONVERT(raw_p_amount USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_amount = raw_p_amount;
    END IF;
    IF raw_p_outcome IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_outcome) > 24 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_outcome <=> CAST(CONVERT(raw_p_outcome USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_outcome = raw_p_outcome;
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    IF v_login = 'vg55_admin' AND (p_action IS NULL OR BINARY p_action NOT IN ('reconcile','resolve')) THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    CALL voltgrid.vg_payment(v_key,IF(v_login='vg55_admin','administrator','system'),CONCAT('DB:',v_login),p_action,p_charge,p_payment,p_method,p_amount,p_outcome);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_refund(
    IN raw_p_key LONGBLOB, IN raw_p_action LONGBLOB, IN raw_p_payment LONGBLOB, IN raw_p_refund LONGBLOB,
IN raw_p_amount LONGBLOB, IN raw_p_reason LONGBLOB,
IN raw_p_outcome LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_action VARCHAR(24);
    DECLARE p_payment BIGINT UNSIGNED;
    DECLARE p_refund BIGINT UNSIGNED;
    DECLARE p_amount VARCHAR(32) CHARACTER SET ascii;
    DECLARE p_reason VARCHAR(32) CHARACTER SET ascii;
    DECLARE p_outcome VARCHAR(24);
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_finance','',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_action IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_action) > 24 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_action <=> CAST(CONVERT(raw_p_action USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_action = raw_p_action;
    END IF;
    IF raw_p_payment IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_payment) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_payment USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_payment AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_payment = CAST(raw_p_payment AS UNSIGNED);
    END IF;
    IF raw_p_refund IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_refund) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_refund USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_refund AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_refund = CAST(raw_p_refund AS UNSIGNED);
    END IF;
    IF raw_p_amount IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_amount) > 32 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_amount <=> CAST(CONVERT(raw_p_amount USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_amount = raw_p_amount;
    END IF;
    IF raw_p_reason IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_reason) > 32 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_reason <=> CAST(CONVERT(raw_p_reason USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_reason = raw_p_reason;
    END IF;
    IF raw_p_outcome IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_outcome) > 24 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_outcome <=> CAST(CONVERT(raw_p_outcome USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_outcome = raw_p_outcome;
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    CALL voltgrid.vg_refund(v_key,'system',CONCAT('DB:',v_login),p_action,p_payment,p_refund,p_amount,p_reason,p_outcome);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_admin_ownership(
    IN raw_p_key LONGBLOB, IN raw_p_vehicle LONGBLOB, IN raw_p_old_user LONGBLOB,
IN raw_p_new_user LONGBLOB, IN raw_p_ownership LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_vehicle INT UNSIGNED;
    DECLARE p_old_user INT UNSIGNED;
    DECLARE p_new_user INT UNSIGNED;
    DECLARE p_ownership INT UNSIGNED;
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_admin','',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_vehicle IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_vehicle) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_vehicle USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_vehicle AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_vehicle = CAST(raw_p_vehicle AS UNSIGNED);
    END IF;
    IF raw_p_old_user IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_old_user) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_old_user USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_old_user AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_old_user = CAST(raw_p_old_user AS UNSIGNED);
    END IF;
    IF raw_p_new_user IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_new_user) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_new_user USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_new_user AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_new_user = CAST(raw_p_new_user AS UNSIGNED);
    END IF;
    IF raw_p_ownership IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_ownership) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_ownership USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_ownership AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_ownership = CAST(raw_p_ownership AS UNSIGNED);
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    CALL voltgrid.vg_transfer_ownership(v_key,'administrator',CONCAT('DB:',v_login),p_vehicle,p_old_user,p_new_user,p_ownership);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_admin_deactivate(
    IN raw_p_key LONGBLOB, IN raw_p_user LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_user INT UNSIGNED;
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_admin','',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_user IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_user) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_user USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_user AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_user = CAST(raw_p_user AS UNSIGNED);
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    CALL voltgrid.vg_deactivate_customer(v_key,'administrator',CONCAT('DB:',v_login),p_user);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_admin_tariff(
    IN raw_p_key LONGBLOB, IN raw_p_family LONGBLOB, IN raw_p_version LONGBLOB,
IN raw_p_from LONGBLOB, IN raw_p_to LONGBLOB, IN raw_p_rate LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_family INT UNSIGNED;
    DECLARE p_version INT UNSIGNED;
    DECLARE p_from DATETIME(6);
    DECLARE p_to DATETIME(6);
    DECLARE p_rate VARCHAR(32) CHARACTER SET ascii;
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_admin','',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_family IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_family) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_family USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_family AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_family = CAST(raw_p_family AS UNSIGNED);
    END IF;
    IF raw_p_version IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_version) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_version USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_version AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_version = CAST(raw_p_version AS UNSIGNED);
    END IF;
    IF raw_p_from IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_from) NOT BETWEEN 19 AND 26
           OR REGEXP_LIKE(CONVERT(raw_p_from USING ascii), '[^0-9 :.-]', 'c')
           OR NOT REGEXP_LIKE(CONVERT(raw_p_from USING ascii),
               '^[1-9][0-9]{3}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01]) ([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]([.][0-9]{1,6})?$', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(SUBSTRING(raw_p_from,9,2) AS UNSIGNED) >
           DAY(LAST_DAY(CONCAT(SUBSTRING(raw_p_from,1,7),'-01'))) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_from = CAST(raw_p_from AS DATETIME(6));
    END IF;
    IF raw_p_to IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_to) NOT BETWEEN 19 AND 26
           OR REGEXP_LIKE(CONVERT(raw_p_to USING ascii), '[^0-9 :.-]', 'c')
           OR NOT REGEXP_LIKE(CONVERT(raw_p_to USING ascii),
               '^[1-9][0-9]{3}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01]) ([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]([.][0-9]{1,6})?$', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(SUBSTRING(raw_p_to,9,2) AS UNSIGNED) >
           DAY(LAST_DAY(CONCAT(SUBSTRING(raw_p_to,1,7),'-01'))) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_to = CAST(raw_p_to AS DATETIME(6));
    END IF;
    IF raw_p_rate IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_rate) > 32 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_rate <=> CAST(CONVERT(raw_p_rate USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_rate = raw_p_rate;
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    CALL voltgrid.vg_publish_tariff(v_key,'administrator',CONCAT('DB:',v_login),p_family,p_version,p_from,p_to,p_rate);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_admin_meter_review(
    IN raw_p_key LONGBLOB, IN raw_p_session LONGBLOB, IN raw_p_evidence LONGBLOB,
IN raw_p_anomaly LONGBLOB, IN raw_p_disposition LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_session BIGINT UNSIGNED;
    DECLARE p_evidence VARBINARY(96);
    DECLARE p_anomaly INT UNSIGNED;
    DECLARE p_disposition VARCHAR(24);
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_admin','',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_session IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_session) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_session USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_session AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_session = CAST(raw_p_session AS UNSIGNED);
    END IF;
    IF raw_p_evidence IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_evidence) > 96 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_evidence = raw_p_evidence;
    END IF;
    IF raw_p_anomaly IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_anomaly) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_anomaly USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_anomaly AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_anomaly = CAST(raw_p_anomaly AS UNSIGNED);
    END IF;
    IF raw_p_disposition IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_disposition) > 24 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_disposition <=> CAST(CONVERT(raw_p_disposition USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_disposition = raw_p_disposition;
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    CALL voltgrid.vg_meter(v_key,'administrator',CONCAT('DB:',v_login),'review',p_session,NULL,NULL,NULL,NULL,NULL,p_evidence,p_anomaly,p_disposition);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_maintenance(
    IN raw_p_key LONGBLOB, IN raw_p_action LONGBLOB, IN raw_p_task LONGBLOB, IN raw_p_station LONGBLOB,
IN raw_p_port LONGBLOB, IN raw_p_tech LONGBLOB, IN raw_p_fault LONGBLOB,
IN raw_p_from LONGBLOB, IN raw_p_to LONGBLOB, IN raw_p_outcome LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_action VARCHAR(24);
    DECLARE p_task BIGINT UNSIGNED;
    DECLARE p_station INT UNSIGNED;
    DECLARE p_port INT UNSIGNED;
    DECLARE p_tech INT UNSIGNED;
    DECLARE p_fault BIGINT UNSIGNED;
    DECLARE p_from DATETIME(6);
    DECLARE p_to DATETIME(6);
    DECLARE p_outcome VARCHAR(96) CHARACTER SET ascii;
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    DECLARE v_tech INT UNSIGNED;
    DECLARE v_actor VARBINARY(96);
    DECLARE v_type VARCHAR(24);
    CALL voltgrid.vg55_require_login('vg55_admin','vg55_technician',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_action IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_action) > 24 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_action <=> CAST(CONVERT(raw_p_action USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_action = raw_p_action;
    END IF;
    IF raw_p_task IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_task) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_task USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_task AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_task = CAST(raw_p_task AS UNSIGNED);
    END IF;
    IF raw_p_station IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_station) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_station USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_station AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_station = CAST(raw_p_station AS UNSIGNED);
    END IF;
    IF raw_p_port IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_port) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_port USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_port AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_port = CAST(raw_p_port AS UNSIGNED);
    END IF;
    IF raw_p_tech IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_tech) NOT BETWEEN 1 AND 10
           OR REGEXP_LIKE(CONVERT(raw_p_tech USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_tech AS DECIMAL(10,0)) > 4294967295 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_tech = CAST(raw_p_tech AS UNSIGNED);
    END IF;
    IF raw_p_fault IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_fault) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_fault USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_fault AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_fault = CAST(raw_p_fault AS UNSIGNED);
    END IF;
    IF raw_p_from IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_from) NOT BETWEEN 19 AND 26
           OR REGEXP_LIKE(CONVERT(raw_p_from USING ascii), '[^0-9 :.-]', 'c')
           OR NOT REGEXP_LIKE(CONVERT(raw_p_from USING ascii),
               '^[1-9][0-9]{3}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01]) ([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]([.][0-9]{1,6})?$', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(SUBSTRING(raw_p_from,9,2) AS UNSIGNED) >
           DAY(LAST_DAY(CONCAT(SUBSTRING(raw_p_from,1,7),'-01'))) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_from = CAST(raw_p_from AS DATETIME(6));
    END IF;
    IF raw_p_to IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_to) NOT BETWEEN 19 AND 26
           OR REGEXP_LIKE(CONVERT(raw_p_to USING ascii), '[^0-9 :.-]', 'c')
           OR NOT REGEXP_LIKE(CONVERT(raw_p_to USING ascii),
               '^[1-9][0-9]{3}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01]) ([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]([.][0-9]{1,6})?$', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(SUBSTRING(raw_p_to,9,2) AS UNSIGNED) >
           DAY(LAST_DAY(CONCAT(SUBSTRING(raw_p_to,1,7),'-01'))) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_to = CAST(raw_p_to AS DATETIME(6));
    END IF;
    IF raw_p_outcome IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_outcome) > 96 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF NOT (raw_p_outcome <=> CAST(CONVERT(raw_p_outcome USING ascii) AS BINARY)) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_outcome = raw_p_outcome;
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    IF v_login = 'vg55_technician' THEN
        IF p_action IS NULL OR BINARY p_action NOT IN ('start','complete','abort') THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
        SELECT technician_id INTO v_tech FROM voltgrid.technicians WHERE technician_code = 'VG55_TECHNICIAN';
        IF v_tech IS NULL OR NOT EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks WHERE task_id = p_task AND technician_id = v_tech) THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51011, MESSAGE_TEXT = 'VG_RUNTIME_SCOPE';
        END IF;
        SET v_actor = CAST(v_tech AS CHAR), v_type = 'technician';
    ELSE
        SET v_actor = CONCAT('DB:',v_login), v_type = 'administrator';
    END IF;
    CALL voltgrid.vg_maintenance(v_key,v_type,v_actor,p_action,p_task,p_station,p_port,p_tech,p_fault,p_from,p_to,p_outcome);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_admin_clearance(
    IN raw_p_key LONGBLOB, IN raw_p_fault LONGBLOB, IN raw_p_safety_ref LONGBLOB
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    DECLARE p_key VARBINARY(64);
    DECLARE p_fault BIGINT UNSIGNED;
    DECLARE p_safety_ref VARBINARY(96);
    DECLARE v_login VARCHAR(32);
    DECLARE v_key VARBINARY(96);
    CALL voltgrid.vg55_require_login('vg55_admin','',v_login);
    IF raw_p_key IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_key) > 64 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_key = raw_p_key;
    END IF;
    IF raw_p_fault IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_fault) NOT BETWEEN 1 AND 20
           OR REGEXP_LIKE(CONVERT(raw_p_fault USING ascii), '[^0-9]', 'c') THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        IF CAST(raw_p_fault AS DECIMAL(20,0)) > 18446744073709551615 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_fault = CAST(raw_p_fault AS UNSIGNED);
    END IF;
    IF raw_p_safety_ref IS NOT NULL THEN
        IF OCTET_LENGTH(raw_p_safety_ref) > 96 THEN
            SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT';
        END IF;
        SET p_safety_ref = raw_p_safety_ref;
    END IF;
    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0 THEN SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51012, MESSAGE_TEXT = 'VG_RUNTIME_INPUT'; END IF;
    SET v_key = CONCAT(v_login,'/',p_key);
    CALL voltgrid.vg_return_to_service(v_key,'administrator',CONCAT('DB:',v_login),p_fault,p_safety_ref);
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_customer_reservations()
SQL SECURITY DEFINER
READS SQL DATA
BEGIN
    DECLARE v_customer INT UNSIGNED;
    CALL voltgrid.vg55_resolve_customer(v_customer);
    SELECT r.reservation_id,r.port_id,r.booked_from,r.booked_until,r.booking_state
      FROM voltgrid.reservations r
      JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
     WHERE o.user_id = v_customer
     ORDER BY r.booked_from,r.reservation_id;
END$$

DELIMITER ;

CREATE DEFINER = 'vg55_owner'@'localhost' SQL SECURITY DEFINER VIEW voltgrid.vg55_analyst_inventory AS
SELECT r.region_code, COUNT(DISTINCT s.station_id) AS station_count,
       COUNT(p.port_id) AS port_count, COALESCE(SUM(p.rated_kw),0) AS total_rated_kw
  FROM voltgrid.regions r LEFT JOIN voltgrid.stations s USING (region_id)
  LEFT JOIN voltgrid.charging_ports p USING (station_id)
 GROUP BY r.region_code;

CREATE DEFINER = 'vg55_owner'@'localhost' SQL SECURITY DEFINER VIEW voltgrid.vg55_audit_events AS
SELECT audit_id, actor_type, HEX(actor_ref) AS actor_ref_hex, target_type,
       HEX(target_ref) AS target_ref_hex, action_code, event_at, recorded_at,
       HEX(correlation_key) AS correlation_key_hex, detail
FROM voltgrid.audit_logs;


-- Source 04_SQL/07_Security/040_grant_runtime_roles.sql
-- Grant only reviewed entry points. The locked owner also needs EXECUTE on its own gateways.
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_booking TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_charging TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_charging TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_expire TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_meter TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_fault TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_assess_energy TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_issue_charge TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_payment TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_refund TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_ownership TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_deactivate TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_tariff TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_meter_review TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_maintenance TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_clearance TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_reservations TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_require_login TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_resolve_customer TO 'vg55_owner'@'localhost';

GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_booking TO 'vg55_r_customer'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_charging TO 'vg55_r_customer'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_charging TO 'vg55_r_ops'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_expire TO 'vg55_r_ops'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_meter TO 'vg55_r_ops'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_fault TO 'vg55_r_ops'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_assess_energy TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_assess_energy TO 'vg55_r_ops'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_issue_charge TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_issue_charge TO 'vg55_r_ops'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_payment TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_payment TO 'vg55_r_finance'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_refund TO 'vg55_r_finance'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_ownership TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_deactivate TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_tariff TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_meter_review TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_maintenance TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_maintenance TO 'vg55_r_technician'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_clearance TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_reservations TO 'vg55_r_customer'@'%';
GRANT SELECT ON voltgrid.vg55_analyst_inventory TO 'vg55_r_analyst'@'%';
GRANT SELECT ON voltgrid.vg55_audit_events TO 'vg55_r_auditor'@'%';

GRANT 'vg55_r_customer'@'%' TO 'vg55_customer'@'localhost';
SET DEFAULT ROLE 'vg55_r_customer'@'%' TO 'vg55_customer'@'localhost';

GRANT 'vg55_r_ops'@'%' TO 'vg55_ops'@'localhost';
SET DEFAULT ROLE 'vg55_r_ops'@'%' TO 'vg55_ops'@'localhost';

GRANT 'vg55_r_admin'@'%' TO 'vg55_admin'@'localhost';
SET DEFAULT ROLE 'vg55_r_admin'@'%' TO 'vg55_admin'@'localhost';

GRANT 'vg55_r_finance'@'%' TO 'vg55_finance'@'localhost';
SET DEFAULT ROLE 'vg55_r_finance'@'%' TO 'vg55_finance'@'localhost';

GRANT 'vg55_r_technician'@'%' TO 'vg55_technician'@'localhost';
SET DEFAULT ROLE 'vg55_r_technician'@'%' TO 'vg55_technician'@'localhost';

GRANT 'vg55_r_analyst'@'%' TO 'vg55_analyst'@'localhost';
SET DEFAULT ROLE 'vg55_r_analyst'@'%' TO 'vg55_analyst'@'localhost';

GRANT 'vg55_r_auditor'@'%' TO 'vg55_auditor'@'localhost';
SET DEFAULT ROLE 'vg55_r_auditor'@'%' TO 'vg55_auditor'@'localhost';


-- Source 04_SQL/07_Security/065_materialize_analyst_inventory.sql
-- Preserve the four-column aggregate and its existing definer and role grant.
ALTER ALGORITHM = TEMPTABLE DEFINER = 'vg55_owner'@'localhost' SQL SECURITY DEFINER
VIEW voltgrid.vg55_analyst_inventory AS
SELECT inventory_totals.region_code, inventory_totals.station_count,
       inventory_totals.port_count, inventory_totals.total_rated_kw
  FROM (
    SELECT r.region_code, COUNT(DISTINCT s.station_id) AS station_count,
           COUNT(p.port_id) AS port_count, COALESCE(SUM(p.rated_kw),0) AS total_rated_kw
      FROM voltgrid.regions AS r
      LEFT JOIN voltgrid.stations AS s ON s.region_id = r.region_id
      LEFT JOIN voltgrid.charging_ports AS p ON p.station_id = s.station_id
     GROUP BY r.region_code
  ) AS inventory_totals;


-- Source 04_SQL/05_Triggers/010_protect_history_updates.sql
-- Install only after runtime provisioning approval and pre-trigger regression.
DELIMITER $$

CREATE DEFINER = 'vg55_owner'@'localhost' TRIGGER voltgrid.vg55_bu_audit_logs
BEFORE UPDATE ON voltgrid.audit_logs
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51001, MESSAGE_TEXT = 'VG_AUDIT_IMMUTABLE';
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' TRIGGER voltgrid.vg55_bu_session_charges
BEFORE UPDATE ON voltgrid.session_charges
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51002, MESSAGE_TEXT = 'VG_CHARGE_IMMUTABLE';
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' TRIGGER voltgrid.vg55_bu_meter_readings
BEFORE UPDATE ON voltgrid.session_energy_records
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51003, MESSAGE_TEXT = 'VG_READING_IMMUTABLE';
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' TRIGGER voltgrid.vg55_bu_receipts
BEFORE UPDATE ON voltgrid.operation_requests
FOR EACH ROW
BEGIN
    IF NOT (NEW.operation_code <=> OLD.operation_code
           AND NEW.request_key <=> OLD.request_key
           AND NEW.input_digest <=> OLD.input_digest
           AND NEW.result_code <=> OLD.result_code
           AND NEW.result_ref <=> OLD.result_ref
           AND NEW.decided_at <=> OLD.decided_at)
       AND NOT (NEW.operation_code <=> OLD.operation_code
           AND NEW.request_key <=> OLD.request_key
           AND NEW.input_digest <=> OLD.input_digest
                AND OLD.result_code = 'IN_FLIGHT' AND NEW.result_code <> 'IN_FLIGHT'
                AND NEW.decided_at >= OLD.decided_at) THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51004, MESSAGE_TEXT = 'VG_RECEIPT_IMMUTABLE';
    END IF;
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' TRIGGER voltgrid.vg55_bu_tariff_versions
BEFORE UPDATE ON voltgrid.tariff_versions
FOR EACH ROW
BEGIN
    IF NOT (NEW.tariff_version_id <=> OLD.tariff_version_id
           AND NEW.tariff_id <=> OLD.tariff_id
           AND NEW.effective_from <=> OLD.effective_from
           AND NEW.published_at <=> OLD.published_at
           AND NEW.rate_cny_per_kwh <=> OLD.rate_cny_per_kwh)
       OR NOT ((NEW.effective_to <=> OLD.effective_to)
               OR (OLD.effective_to IS NULL AND NEW.effective_to > OLD.effective_from)) THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51005, MESSAGE_TEXT = 'VG_TARIFF_IMMUTABLE';
    END IF;
END$$

DELIMITER ;


-- Source 04_SQL/05_Triggers/020_protect_history_deletes.sql
-- Install after all committed fixture tests have been cleaned up and counts verified.
DELIMITER $$

CREATE DEFINER = 'vg55_owner'@'localhost' TRIGGER voltgrid.vg55_bd_audit_logs
BEFORE DELETE ON voltgrid.audit_logs
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51001, MESSAGE_TEXT = 'VG_AUDIT_IMMUTABLE';
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' TRIGGER voltgrid.vg55_bd_session_charges
BEFORE DELETE ON voltgrid.session_charges
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51002, MESSAGE_TEXT = 'VG_CHARGE_IMMUTABLE';
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' TRIGGER voltgrid.vg55_bd_meter_readings
BEFORE DELETE ON voltgrid.session_energy_records
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51003, MESSAGE_TEXT = 'VG_READING_IMMUTABLE';
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' TRIGGER voltgrid.vg55_bd_receipts
BEFORE DELETE ON voltgrid.operation_requests
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51004, MESSAGE_TEXT = 'VG_RECEIPT_IMMUTABLE';
END$$

CREATE DEFINER = 'vg55_owner'@'localhost' TRIGGER voltgrid.vg55_bd_tariff_versions
BEFORE DELETE ON voltgrid.tariff_versions
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 51005, MESSAGE_TEXT = 'VG_TARIFF_IMMUTABLE';
END$$

DELIMITER ;
