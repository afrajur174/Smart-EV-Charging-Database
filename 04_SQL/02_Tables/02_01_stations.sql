-- VoltGrid dependency layer 2. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`stations` (
    `station_id` INT UNSIGNED NOT NULL,
    `station_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `region_id` INT UNSIGNED NOT NULL,
    `operator_id` INT UNSIGNED NOT NULL,
    `name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    `location_label` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    `commissioned_at` DATETIME(6) NULL DEFAULT NULL,
    PRIMARY KEY (`station_id`),
    UNIQUE KEY `uq_stations_station_code` (`station_code`),
    KEY `ix_stations_region_id` (`region_id`),
    KEY `ix_stations_operator_id` (`operator_id`),
    CONSTRAINT `fk_stations_region_id` FOREIGN KEY (`region_id`)
        REFERENCES `voltgrid`.`regions` (`region_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_stations_operator_id` FOREIGN KEY (`operator_id`)
        REFERENCES `voltgrid`.`operators` (`operator_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_stations_station_id` CHECK (`station_id` > 0),
    CONSTRAINT `ck_stations_station_code` CHECK (CHAR_LENGTH(`station_code`) > 0 AND NOT REGEXP_LIKE(`station_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_stations_region_id` CHECK (`region_id` > 0),
    CONSTRAINT `ck_stations_operator_id` CHECK (`operator_id` > 0),
    CONSTRAINT `ck_stations_name` CHECK (LENGTH(`name`) > 0),
    CONSTRAINT `ck_stations_location_label` CHECK (LENGTH(`location_label`) > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
