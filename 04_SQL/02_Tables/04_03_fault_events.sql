-- VoltGrid dependency layer 4. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`fault_events` (
    `fault_id` BIGINT UNSIGNED NOT NULL,
    `station_id` INT UNSIGNED NULL DEFAULT NULL,
    `port_id` INT UNSIGNED NULL DEFAULT NULL,
    `occurred_at` DATETIME(6) NULL DEFAULT NULL,
    `detected_at` DATETIME(6) NOT NULL,
    `detected_class` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `fault_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `cleared_at` DATETIME(6) NULL DEFAULT NULL,
    `description` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`fault_id`),
    KEY `ix_fault_events_station_id` (`station_id`),
    KEY `ix_fault_events_port_id` (`port_id`),
    CONSTRAINT `fk_fault_events_station_id` FOREIGN KEY (`station_id`)
        REFERENCES `voltgrid`.`stations` (`station_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_fault_events_port_id` FOREIGN KEY (`port_id`)
        REFERENCES `voltgrid`.`charging_ports` (`port_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_fault_events_fault_id` CHECK (`fault_id` > 0),
    CONSTRAINT `ck_fault_events_station_id` CHECK (`station_id` > 0),
    CONSTRAINT `ck_fault_events_port_id` CHECK (`port_id` > 0),
    CONSTRAINT `ck_fault_events_detected_class` CHECK (CAST(`detected_class` AS BINARY) IN ('nonblocking', 'blocking', 'critical')),
    CONSTRAINT `ck_fault_events_fault_state` CHECK (CAST(`fault_state` AS BINARY) IN ('detected', 'acknowledged', 'cleared')),
    CONSTRAINT `ck_fault_events_description` CHECK (LENGTH(`description`) > 0),
    CONSTRAINT `ck_fault_events_one_target` CHECK ((`station_id` IS NULL) <> (`port_id` IS NULL)),
    CONSTRAINT `ck_fault_events_clearance` CHECK (((`fault_state` = 'cleared' AND `cleared_at` IS NOT NULL AND `cleared_at` >= `detected_at`) OR (`fault_state` <> 'cleared' AND `cleared_at` IS NULL)))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
