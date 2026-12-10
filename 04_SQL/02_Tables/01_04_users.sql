-- VoltGrid dependency layer 1. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`users` (
    `user_id` INT UNSIGNED NOT NULL,
    `user_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `display_name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    `eligibility` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'active',
    `registered_at` DATETIME(6) NOT NULL,
    PRIMARY KEY (`user_id`),
    UNIQUE KEY `uq_users_user_code` (`user_code`),
    CONSTRAINT `ck_users_user_id` CHECK (`user_id` > 0),
    CONSTRAINT `ck_users_user_code` CHECK (CHAR_LENGTH(`user_code`) > 0 AND NOT REGEXP_LIKE(`user_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_users_display_name` CHECK (LENGTH(`display_name`) > 0),
    CONSTRAINT `ck_users_eligibility` CHECK (CAST(`eligibility` AS BINARY) IN ('active', 'deactivated'))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
