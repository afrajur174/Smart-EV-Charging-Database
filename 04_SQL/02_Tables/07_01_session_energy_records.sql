-- VoltGrid dependency layer 7. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`session_energy_records` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `reading_no` INT UNSIGNED NOT NULL,
    `event_token` VARBINARY(96) NOT NULL,
    `segment_no` SMALLINT UNSIGNED NULL DEFAULT NULL,
    `observed_meter` VARBINARY(96) NOT NULL,
    `observed_at` DATETIME(6) NOT NULL,
    `received_at` DATETIME(6) NOT NULL,
    `cumulative_kwh` DECIMAL(16,3) NOT NULL,
    PRIMARY KEY (`session_id`, `reading_no`),
    UNIQUE KEY `uq_session_energy_records_session_id_event_token` (`session_id`, `event_token`),
    KEY `ix_session_energy_records_session_id_segment_no` (`session_id`, `segment_no`),
    CONSTRAINT `fk_session_energy_records_session_id` FOREIGN KEY (`session_id`)
        REFERENCES `voltgrid`.`charging_sessions` (`session_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_session_energy_records_session_id_segment_no` FOREIGN KEY (`session_id`, `segment_no`)
        REFERENCES `voltgrid`.`meter_segments` (`session_id`, `segment_no`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_session_energy_records_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_session_energy_records_reading_no` CHECK (`reading_no` > 0),
    CONSTRAINT `ck_session_energy_records_event_token` CHECK (LENGTH(`event_token`) > 0),
    CONSTRAINT `ck_session_energy_records_segment_no` CHECK (`segment_no` > 0),
    CONSTRAINT `ck_session_energy_records_observed_meter` CHECK (LENGTH(`observed_meter`) > 0),
    CONSTRAINT `ck_session_energy_records_cumulative_kwh` CHECK (`cumulative_kwh` >= 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
