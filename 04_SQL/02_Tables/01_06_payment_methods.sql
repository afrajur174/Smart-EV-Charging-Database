-- VoltGrid dependency layer 1. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`payment_methods` (
    `method_id` INT UNSIGNED NOT NULL,
    `method_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    `enabled` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    PRIMARY KEY (`method_id`),
    UNIQUE KEY `uq_payment_methods_method_code` (`method_code`),
    CONSTRAINT `ck_payment_methods_method_id` CHECK (`method_id` > 0),
    CONSTRAINT `ck_payment_methods_method_code` CHECK (CHAR_LENGTH(`method_code`) > 0 AND NOT REGEXP_LIKE(`method_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_payment_methods_name` CHECK (LENGTH(`name`) > 0),
    CONSTRAINT `ck_payment_methods_enabled` CHECK (`enabled` IN (0, 1))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
