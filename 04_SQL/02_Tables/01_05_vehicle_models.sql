-- VoltGrid dependency layer 1. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`vehicle_models` (
    `model_id` INT UNSIGNED NOT NULL,
    `model_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    `capacity_kwh` DECIMAL(12,3) NULL DEFAULT NULL,
    PRIMARY KEY (`model_id`),
    UNIQUE KEY `uq_vehicle_models_model_code` (`model_code`),
    CONSTRAINT `ck_vehicle_models_model_id` CHECK (`model_id` > 0),
    CONSTRAINT `ck_vehicle_models_model_code` CHECK (CHAR_LENGTH(`model_code`) > 0 AND NOT REGEXP_LIKE(`model_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_vehicle_models_name` CHECK (LENGTH(`name`) > 0),
    CONSTRAINT `ck_vehicle_models_capacity_kwh` CHECK (`capacity_kwh` > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
