-- VoltGrid dependency layer 8. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`assessment_readings` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `revision` INT UNSIGNED NOT NULL,
    `reading_no` INT UNSIGNED NOT NULL,
    `role` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    PRIMARY KEY (`session_id`, `revision`, `reading_no`),
    KEY `ix_assessment_readings_session_id_reading_no` (`session_id`, `reading_no`),
    CONSTRAINT `fk_assessment_readings_session_id_revision` FOREIGN KEY (`session_id`, `revision`)
        REFERENCES `voltgrid`.`session_energy_assessments` (`session_id`, `revision`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_assessment_readings_session_id_reading_no` FOREIGN KEY (`session_id`, `reading_no`)
        REFERENCES `voltgrid`.`session_energy_records` (`session_id`, `reading_no`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_assessment_readings_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_assessment_readings_revision` CHECK (`revision` > 0),
    CONSTRAINT `ck_assessment_readings_reading_no` CHECK (`reading_no` > 0),
    CONSTRAINT `ck_assessment_readings_role` CHECK (CAST(`role` AS BINARY) IN ('start', 'interior', 'end'))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
