-- VoltGrid dependency layer 6. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`session_energy_assessments` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `revision` INT UNSIGNED NOT NULL,
    `validation_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `evidence_cutoff` DATETIME(6) NOT NULL,
    `accepted_kwh` DECIMAL(12,3) NULL DEFAULT NULL,
    `reviewed_at` DATETIME(6) NULL DEFAULT NULL,
    `reviewer_ref` VARBINARY(96) NULL DEFAULT NULL,
    `method_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    PRIMARY KEY (`session_id`, `revision`),
    CONSTRAINT `fk_session_energy_assessments_session_id` FOREIGN KEY (`session_id`)
        REFERENCES `voltgrid`.`charging_sessions` (`session_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_session_energy_assessments_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_session_energy_assessments_revision` CHECK (`revision` > 0),
    CONSTRAINT `ck_session_energy_assessments_validation_state` CHECK (CAST(`validation_state` AS BINARY) IN ('under_review', 'accepted', 'rejected', 'superseded')),
    CONSTRAINT `ck_session_energy_assessments_accepted_kwh` CHECK (`accepted_kwh` >= 0),
    CONSTRAINT `ck_session_energy_assessments_reviewer_ref` CHECK (LENGTH(`reviewer_ref`) > 0),
    CONSTRAINT `ck_session_energy_assessments_method_code` CHECK (CHAR_LENGTH(`method_code`) > 0 AND NOT REGEXP_LIKE(`method_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_session_energy_assessments_accepted_evidence` CHECK (`validation_state` NOT IN ('accepted', 'superseded') OR (`accepted_kwh` IS NOT NULL AND `reviewed_at` IS NOT NULL AND `reviewer_ref` IS NOT NULL)),
    CONSTRAINT `ck_session_energy_assessments_review_order` CHECK (`reviewed_at` IS NULL OR `reviewed_at` >= `evidence_cutoff`)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
