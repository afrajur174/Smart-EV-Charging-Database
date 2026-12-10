-- VoltGrid dependency layer 9. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`refunds` (
    `refund_id` BIGINT UNSIGNED NOT NULL,
    `payment_id` BIGINT UNSIGNED NOT NULL,
    `refund_key` VARBINARY(96) NOT NULL,
    `amount_cny` DECIMAL(14,2) NOT NULL,
    `refund_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `requested_at` DATETIME(6) NOT NULL,
    `resolved_at` DATETIME(6) NULL DEFAULT NULL,
    `reason` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`refund_id`),
    UNIQUE KEY `uq_refunds_refund_key` (`refund_key`),
    KEY `ix_refunds_payment_id` (`payment_id`),
    CONSTRAINT `fk_refunds_payment_id` FOREIGN KEY (`payment_id`)
        REFERENCES `voltgrid`.`payments` (`payment_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_refunds_refund_id` CHECK (`refund_id` > 0),
    CONSTRAINT `ck_refunds_payment_id` CHECK (`payment_id` > 0),
    CONSTRAINT `ck_refunds_refund_key` CHECK (LENGTH(`refund_key`) > 0),
    CONSTRAINT `ck_refunds_amount_cny` CHECK (`amount_cny` > 0),
    CONSTRAINT `ck_refunds_refund_state` CHECK (CAST(`refund_state` AS BINARY) IN ('pending', 'succeeded', 'failed', 'canceled')),
    CONSTRAINT `ck_refunds_reason` CHECK (LENGTH(`reason`) > 0),
    CONSTRAINT `ck_refunds_resolution` CHECK (((`refund_state` IN ('pending') AND `resolved_at` IS NULL) OR (`refund_state` NOT IN ('pending') AND `resolved_at` IS NOT NULL AND `resolved_at` >= `requested_at`)))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
