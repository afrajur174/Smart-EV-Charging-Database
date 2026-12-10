-- VoltGrid dependency layer 7. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`session_charges` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `assessment_revision` INT UNSIGNED NOT NULL,
    `billed_kwh` DECIMAL(12,3) NOT NULL,
    `applied_rate` DECIMAL(10,4) NOT NULL,
    `rounding_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'HALF_UP_2',
    `amount_cny` DECIMAL(14,2) NOT NULL,
    `issued_at` DATETIME(6) NOT NULL,
    PRIMARY KEY (`session_id`),
    KEY `ix_session_charges_session_id_assessment_revision` (`session_id`, `assessment_revision`),
    CONSTRAINT `fk_session_charges_session_id_assessment_revision` FOREIGN KEY (`session_id`, `assessment_revision`)
        REFERENCES `voltgrid`.`session_energy_assessments` (`session_id`, `revision`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_session_charges_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_session_charges_assessment_revision` CHECK (`assessment_revision` > 0),
    CONSTRAINT `ck_session_charges_billed_kwh` CHECK (`billed_kwh` >= 0),
    CONSTRAINT `ck_session_charges_applied_rate` CHECK (`applied_rate` >= 0),
    CONSTRAINT `ck_session_charges_rounding_code` CHECK (CAST(`rounding_code` AS BINARY) = 'HALF_UP_2'),
    CONSTRAINT `ck_session_charges_amount_cny` CHECK (`amount_cny` >= 0),
    CONSTRAINT `ck_session_charges_billed_amount` CHECK (`amount_cny` = ROUND(`billed_kwh` * `applied_rate`, 2))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
