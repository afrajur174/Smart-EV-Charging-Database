-- VoltGrid dependency layer 1. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`audit_logs` (
    `audit_id` BIGINT UNSIGNED NOT NULL,
    `actor_type` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `actor_ref` VARBINARY(96) NOT NULL,
    `actor_label` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    `target_type` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `target_ref` VARBINARY(96) NOT NULL,
    `action_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `event_at` DATETIME(6) NOT NULL,
    `recorded_at` DATETIME(6) NOT NULL,
    `correlation_key` VARBINARY(96) NOT NULL,
    `detail` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`audit_id`),
    CONSTRAINT `ck_audit_logs_audit_id` CHECK (`audit_id` > 0),
    CONSTRAINT `ck_audit_logs_actor_type` CHECK (CAST(`actor_type` AS BINARY) IN ('customer', 'technician', 'administrator', 'system')),
    CONSTRAINT `ck_audit_logs_actor_ref` CHECK (LENGTH(`actor_ref`) > 0),
    CONSTRAINT `ck_audit_logs_actor_label` CHECK (LENGTH(`actor_label`) > 0),
    CONSTRAINT `ck_audit_logs_target_type` CHECK (CHAR_LENGTH(`target_type`) > 0 AND NOT REGEXP_LIKE(`target_type`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_audit_logs_target_ref` CHECK (LENGTH(`target_ref`) > 0),
    CONSTRAINT `ck_audit_logs_action_code` CHECK (CHAR_LENGTH(`action_code`) > 0 AND NOT REGEXP_LIKE(`action_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_audit_logs_correlation_key` CHECK (LENGTH(`correlation_key`) > 0),
    CONSTRAINT `ck_audit_logs_detail` CHECK (LENGTH(`detail`) > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
