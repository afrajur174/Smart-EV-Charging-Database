-- VoltGrid dependency layer 8. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`payments` (
    `payment_id` BIGINT UNSIGNED NOT NULL,
    `charge_session_id` BIGINT UNSIGNED NOT NULL,
    `method_id` INT UNSIGNED NOT NULL,
    `attempt_key` VARBINARY(96) NOT NULL,
    `requested_amount` DECIMAL(14,2) NOT NULL,
    `payment_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `requested_at` DATETIME(6) NOT NULL,
    `resolved_at` DATETIME(6) NULL DEFAULT NULL,
    `outcome_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NULL DEFAULT NULL,
    PRIMARY KEY (`payment_id`),
    UNIQUE KEY `uq_payments_attempt_key` (`attempt_key`),
    KEY `ix_payments_charge_session_id` (`charge_session_id`),
    KEY `ix_payments_method_id` (`method_id`),
    CONSTRAINT `fk_payments_charge_session_id` FOREIGN KEY (`charge_session_id`)
        REFERENCES `voltgrid`.`session_charges` (`session_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_payments_method_id` FOREIGN KEY (`method_id`)
        REFERENCES `voltgrid`.`payment_methods` (`method_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_payments_payment_id` CHECK (`payment_id` > 0),
    CONSTRAINT `ck_payments_charge_session_id` CHECK (`charge_session_id` > 0),
    CONSTRAINT `ck_payments_method_id` CHECK (`method_id` > 0),
    CONSTRAINT `ck_payments_attempt_key` CHECK (LENGTH(`attempt_key`) > 0),
    CONSTRAINT `ck_payments_requested_amount` CHECK (`requested_amount` > 0),
    CONSTRAINT `ck_payments_payment_state` CHECK (CAST(`payment_state` AS BINARY) IN ('pending', 'reconciliation_required', 'succeeded', 'failed', 'canceled')),
    CONSTRAINT `ck_payments_outcome_code` CHECK (CHAR_LENGTH(`outcome_code`) > 0 AND NOT REGEXP_LIKE(`outcome_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_payments_resolution` CHECK (((`payment_state` IN ('pending', 'reconciliation_required') AND `resolved_at` IS NULL) OR (`payment_state` NOT IN ('pending', 'reconciliation_required') AND `resolved_at` IS NOT NULL AND `resolved_at` >= `requested_at`)))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
