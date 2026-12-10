-- VoltGrid dependency layer 8. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`metering_anomalies` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `anomaly_no` INT UNSIGNED NOT NULL,
    `reading_no` INT UNSIGNED NULL DEFAULT NULL,
    `kind` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `material` TINYINT UNSIGNED NOT NULL,
    `expected_at` DATETIME(6) NULL DEFAULT NULL,
    `detected_at` DATETIME(6) NOT NULL,
    `disposition` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'open',
    `evidence` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`session_id`, `anomaly_no`),
    KEY `ix_metering_anomalies_session_id_reading_no` (`session_id`, `reading_no`),
    CONSTRAINT `fk_metering_anomalies_session_id` FOREIGN KEY (`session_id`)
        REFERENCES `voltgrid`.`charging_sessions` (`session_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_metering_anomalies_session_id_reading_no` FOREIGN KEY (`session_id`, `reading_no`)
        REFERENCES `voltgrid`.`session_energy_records` (`session_id`, `reading_no`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_metering_anomalies_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_metering_anomalies_anomaly_no` CHECK (`anomaly_no` > 0),
    CONSTRAINT `ck_metering_anomalies_reading_no` CHECK (`reading_no` > 0),
    CONSTRAINT `ck_metering_anomalies_kind` CHECK (CAST(`kind` AS BINARY) IN ('missing_start', 'missing_end', 'missing_interior', 'reset', 'negative_delta', 'power_limit', 'meter_mismatch', 'duplicate_conflict', 'late_reading', 'historical_conflict')),
    CONSTRAINT `ck_metering_anomalies_material` CHECK (`material` IN (0, 1)),
    CONSTRAINT `ck_metering_anomalies_disposition` CHECK (CAST(`disposition` AS BINARY) IN ('open', 'accepted_evidence', 'rejected_evidence', 'reconciled')),
    CONSTRAINT `ck_metering_anomalies_evidence` CHECK (LENGTH(`evidence`) > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
