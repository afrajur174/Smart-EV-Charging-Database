-- VoltGrid dependency layer 2. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`vehicles` (
    `vehicle_id` INT UNSIGNED NOT NULL,
    `vehicle_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `model_id` INT UNSIGNED NOT NULL,
    `registered_at` DATETIME(6) NOT NULL,
    PRIMARY KEY (`vehicle_id`),
    UNIQUE KEY `uq_vehicles_vehicle_code` (`vehicle_code`),
    KEY `ix_vehicles_model_id` (`model_id`),
    CONSTRAINT `fk_vehicles_model_id` FOREIGN KEY (`model_id`)
        REFERENCES `voltgrid`.`vehicle_models` (`model_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_vehicles_vehicle_id` CHECK (`vehicle_id` > 0),
    CONSTRAINT `ck_vehicles_vehicle_code` CHECK (CHAR_LENGTH(`vehicle_code`) > 0 AND NOT REGEXP_LIKE(`vehicle_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_vehicles_model_id` CHECK (`model_id` > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
