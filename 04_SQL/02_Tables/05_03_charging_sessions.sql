-- VoltGrid dependency layer 5. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`charging_sessions` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `port_id` INT UNSIGNED NOT NULL,
    `ownership_id` INT UNSIGNED NOT NULL,
    `reservation_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `tariff_version_id` INT UNSIGNED NULL DEFAULT NULL,
    `primary_fault_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `session_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `initiated_at` DATETIME(6) NOT NULL,
    `started_at` DATETIME(6) NULL DEFAULT NULL,
    `terminal_at` DATETIME(6) NULL DEFAULT NULL,
    `authorized_until` DATETIME(6) NULL DEFAULT NULL,
    `meter_identity` VARBINARY(96) NULL DEFAULT NULL,
    `end_reason` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
    PRIMARY KEY (`session_id`),
    UNIQUE KEY `uq_charging_sessions_reservation_id` (`reservation_id`),
    KEY `ix_charging_sessions_port_id` (`port_id`),
    KEY `ix_charging_sessions_ownership_id` (`ownership_id`),
    KEY `ix_charging_sessions_tariff_version_id` (`tariff_version_id`),
    KEY `ix_charging_sessions_primary_fault_id` (`primary_fault_id`),
    CONSTRAINT `fk_charging_sessions_port_id` FOREIGN KEY (`port_id`)
        REFERENCES `voltgrid`.`charging_ports` (`port_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_charging_sessions_ownership_id` FOREIGN KEY (`ownership_id`)
        REFERENCES `voltgrid`.`vehicle_ownerships` (`ownership_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_charging_sessions_reservation_id` FOREIGN KEY (`reservation_id`)
        REFERENCES `voltgrid`.`reservations` (`reservation_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_charging_sessions_tariff_version_id` FOREIGN KEY (`tariff_version_id`)
        REFERENCES `voltgrid`.`tariff_versions` (`tariff_version_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_charging_sessions_primary_fault_id` FOREIGN KEY (`primary_fault_id`)
        REFERENCES `voltgrid`.`fault_events` (`fault_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_charging_sessions_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_charging_sessions_port_id` CHECK (`port_id` > 0),
    CONSTRAINT `ck_charging_sessions_ownership_id` CHECK (`ownership_id` > 0),
    CONSTRAINT `ck_charging_sessions_reservation_id` CHECK (`reservation_id` > 0),
    CONSTRAINT `ck_charging_sessions_tariff_version_id` CHECK (`tariff_version_id` > 0),
    CONSTRAINT `ck_charging_sessions_primary_fault_id` CHECK (`primary_fault_id` > 0),
    CONSTRAINT `ck_charging_sessions_session_state` CHECK (CAST(`session_state` AS BINARY) IN ('initiated', 'charging', 'completed', 'interrupted', 'failed', 'canceled')),
    CONSTRAINT `ck_charging_sessions_meter_identity` CHECK (LENGTH(`meter_identity`) > 0),
    CONSTRAINT `ck_charging_sessions_end_reason` CHECK (LENGTH(`end_reason`) > 0),
    CONSTRAINT `ck_charging_sessions_precharge` CHECK ((`session_state` NOT IN ('initiated', 'failed', 'canceled')) OR (`started_at` IS NULL AND `authorized_until` IS NULL AND `meter_identity` IS NULL AND `tariff_version_id` IS NULL AND `reservation_id` IS NULL)),
    CONSTRAINT `ck_charging_sessions_charging_times` CHECK ((`session_state` NOT IN ('charging', 'completed', 'interrupted')) OR (`started_at` IS NOT NULL AND `started_at` >= `initiated_at` AND TIMESTAMPDIFF(MICROSECOND, `initiated_at`, `started_at`) < 120000000 AND `authorized_until` IS NOT NULL AND `authorized_until` > `started_at` AND `meter_identity` IS NOT NULL AND `tariff_version_id` IS NOT NULL)),
    CONSTRAINT `ck_charging_sessions_terminal` CHECK (((`session_state` IN ('initiated', 'charging') AND `terminal_at` IS NULL) OR (`session_state` IN ('failed', 'canceled') AND `terminal_at` IS NOT NULL AND `terminal_at` >= `initiated_at`) OR (`session_state` IN ('completed', 'interrupted') AND `terminal_at` IS NOT NULL AND `started_at` IS NOT NULL AND `terminal_at` BETWEEN `started_at` AND `authorized_until`))),
    CONSTRAINT `ck_charging_sessions_fault_state` CHECK (`primary_fault_id` IS NULL OR `session_state` = 'interrupted')
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
