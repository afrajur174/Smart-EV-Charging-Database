-- VoltGrid dependency layer 1. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`connector_types` (
    `connector_type_id` INT UNSIGNED NOT NULL,
    `connector_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `mode` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`connector_type_id`),
    UNIQUE KEY `uq_connector_types_connector_code` (`connector_code`),
    CONSTRAINT `ck_connector_types_connector_type_id` CHECK (`connector_type_id` > 0),
    CONSTRAINT `ck_connector_types_connector_code` CHECK (CHAR_LENGTH(`connector_code`) > 0 AND NOT REGEXP_LIKE(`connector_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_connector_types_mode` CHECK (CAST(`mode` AS BINARY) IN ('ac', 'dc')),
    CONSTRAINT `ck_connector_types_name` CHECK (LENGTH(`name`) > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
