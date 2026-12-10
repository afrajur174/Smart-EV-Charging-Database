-- VoltGrid dependency layer 3. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`charging_ports` (
    `port_id` INT UNSIGNED NOT NULL,
    `station_id` INT UNSIGNED NOT NULL,
    `port_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `connector_type_id` INT UNSIGNED NOT NULL,
    `rated_kw` DECIMAL(8,3) NOT NULL,
    `commissioned_at` DATETIME(6) NULL DEFAULT NULL,
    PRIMARY KEY (`port_id`),
    UNIQUE KEY `uq_charging_ports_station_id_port_code` (`station_id`, `port_code`),
    KEY `ix_charging_ports_connector_type_id` (`connector_type_id`),
    CONSTRAINT `fk_charging_ports_station_id` FOREIGN KEY (`station_id`)
        REFERENCES `voltgrid`.`stations` (`station_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_charging_ports_connector_type_id` FOREIGN KEY (`connector_type_id`)
        REFERENCES `voltgrid`.`connector_types` (`connector_type_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_charging_ports_port_id` CHECK (`port_id` > 0),
    CONSTRAINT `ck_charging_ports_station_id` CHECK (`station_id` > 0),
    CONSTRAINT `ck_charging_ports_port_code` CHECK (CHAR_LENGTH(`port_code`) > 0 AND NOT REGEXP_LIKE(`port_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_charging_ports_connector_type_id` CHECK (`connector_type_id` > 0),
    CONSTRAINT `ck_charging_ports_rated_kw` CHECK (`rated_kw` > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
