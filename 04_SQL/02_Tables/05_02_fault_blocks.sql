-- VoltGrid dependency layer 5. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`fault_blocks` (
    `fault_id` BIGINT UNSIGNED NOT NULL,
    `block_from` DATETIME(6) NOT NULL,
    `block_until` DATETIME(6) NULL DEFAULT NULL,
    `block_kind` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    PRIMARY KEY (`fault_id`, `block_from`),
    CONSTRAINT `fk_fault_blocks_fault_id` FOREIGN KEY (`fault_id`)
        REFERENCES `voltgrid`.`fault_events` (`fault_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_fault_blocks_fault_id` CHECK (`fault_id` > 0),
    CONSTRAINT `ck_fault_blocks_block_kind` CHECK (CAST(`block_kind` AS BINARY) IN ('blocking', 'critical')),
    CONSTRAINT `ck_fault_blocks_ordered_interval` CHECK (`block_until` IS NULL OR `block_until` > `block_from`)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
