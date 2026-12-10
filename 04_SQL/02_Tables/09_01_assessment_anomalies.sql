-- VoltGrid dependency layer 9. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`assessment_anomalies` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `revision` INT UNSIGNED NOT NULL,
    `anomaly_no` INT UNSIGNED NOT NULL,
    `disposition_snapshot` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `material_snapshot` TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (`session_id`, `revision`, `anomaly_no`),
    KEY `ix_assessment_anomalies_session_id_anomaly_no` (`session_id`, `anomaly_no`),
    CONSTRAINT `fk_assessment_anomalies_session_id_revision` FOREIGN KEY (`session_id`, `revision`)
        REFERENCES `voltgrid`.`session_energy_assessments` (`session_id`, `revision`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_assessment_anomalies_session_id_anomaly_no` FOREIGN KEY (`session_id`, `anomaly_no`)
        REFERENCES `voltgrid`.`metering_anomalies` (`session_id`, `anomaly_no`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_assessment_anomalies_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_assessment_anomalies_revision` CHECK (`revision` > 0),
    CONSTRAINT `ck_assessment_anomalies_anomaly_no` CHECK (`anomaly_no` > 0),
    CONSTRAINT `ck_assessment_anomalies_disposition_snapshot` CHECK (CAST(`disposition_snapshot` AS BINARY) IN ('open', 'accepted_evidence', 'rejected_evidence', 'reconciled')),
    CONSTRAINT `ck_assessment_anomalies_material_snapshot` CHECK (`material_snapshot` IN (0, 1))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
