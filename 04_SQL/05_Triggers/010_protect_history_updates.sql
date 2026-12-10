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
