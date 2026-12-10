-- VoltGrid dependency layer 1. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`operation_requests` (
    `operation_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `request_key` VARBINARY(96) NOT NULL,
    `input_digest` BINARY(32) NOT NULL,
    `result_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `result_ref` VARBINARY(96) NULL DEFAULT NULL,
    `decided_at` DATETIME(6) NOT NULL,
    PRIMARY KEY (`operation_code`, `request_key`),
    CONSTRAINT `ck_operation_requests_operation_code` CHECK (CHAR_LENGTH(`operation_code`) > 0 AND NOT REGEXP_LIKE(`operation_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_operation_requests_request_key` CHECK (LENGTH(`request_key`) > 0),
    CONSTRAINT `ck_operation_requests_result_code` CHECK (CHAR_LENGTH(`result_code`) > 0 AND NOT REGEXP_LIKE(`result_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_operation_requests_result_ref` CHECK (LENGTH(`result_ref`) > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
