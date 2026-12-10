-- VoltGrid dependency layer 1. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`operators` (
    `operator_id` INT UNSIGNED NOT NULL,
    `operator_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`operator_id`),
    UNIQUE KEY `uq_operators_operator_code` (`operator_code`),
    CONSTRAINT `ck_operators_operator_id` CHECK (`operator_id` > 0),
    CONSTRAINT `ck_operators_operator_code` CHECK (CHAR_LENGTH(`operator_code`) > 0 AND NOT REGEXP_LIKE(`operator_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_operators_name` CHECK (LENGTH(`name`) > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
