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
