-- VoltGrid dependency layer 4. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`port_status_history` (
    `port_id` INT UNSIGNED NOT NULL,
    `effective_from` DATETIME(6) NOT NULL,
    `effective_to` DATETIME(6) NULL DEFAULT NULL,
    `admin_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `reason` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`port_id`, `effective_from`),
    CONSTRAINT `fk_port_status_history_port_id` FOREIGN KEY (`port_id`)
        REFERENCES `voltgrid`.`charging_ports` (`port_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_port_status_history_port_id` CHECK (`port_id` > 0),
    CONSTRAINT `ck_port_status_history_admin_state` CHECK (CAST(`admin_state` AS BINARY) IN ('registered', 'in_service', 'suspended', 'retired')),
    CONSTRAINT `ck_port_status_history_reason` CHECK (LENGTH(`reason`) > 0),
    CONSTRAINT `ck_port_status_history_ordered_interval` CHECK (`effective_to` IS NULL OR `effective_to` > `effective_from`)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
