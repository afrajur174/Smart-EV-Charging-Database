-- VoltGrid dependency layer 3. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`station_status_history` (
    `station_id` INT UNSIGNED NOT NULL,
    `effective_from` DATETIME(6) NOT NULL,
    `effective_to` DATETIME(6) NULL DEFAULT NULL,
    `admin_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `reason` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`station_id`, `effective_from`),
    CONSTRAINT `fk_station_status_history_station_id` FOREIGN KEY (`station_id`)
        REFERENCES `voltgrid`.`stations` (`station_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_station_status_history_station_id` CHECK (`station_id` > 0),
    CONSTRAINT `ck_station_status_history_admin_state` CHECK (CAST(`admin_state` AS BINARY) IN ('registered', 'in_service', 'suspended', 'retired')),
    CONSTRAINT `ck_station_status_history_reason` CHECK (LENGTH(`reason`) > 0),
    CONSTRAINT `ck_station_status_history_ordered_interval` CHECK (`effective_to` IS NULL OR `effective_to` > `effective_from`)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
