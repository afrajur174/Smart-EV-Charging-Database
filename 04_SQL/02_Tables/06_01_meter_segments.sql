-- VoltGrid dependency layer 6. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`meter_segments` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `segment_no` SMALLINT UNSIGNED NOT NULL,
    `effective_from` DATETIME(6) NOT NULL,
    `evidence_ref` VARBINARY(96) NULL DEFAULT NULL,
    PRIMARY KEY (`session_id`, `segment_no`),
    CONSTRAINT `fk_meter_segments_session_id` FOREIGN KEY (`session_id`)
        REFERENCES `voltgrid`.`charging_sessions` (`session_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_meter_segments_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_meter_segments_segment_no` CHECK (`segment_no` > 0),
    CONSTRAINT `ck_meter_segments_evidence_ref` CHECK (LENGTH(`evidence_ref`) > 0),
    CONSTRAINT `ck_meter_segments_reset_evidence` CHECK (`segment_no` = 1 OR `evidence_ref` IS NOT NULL)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
