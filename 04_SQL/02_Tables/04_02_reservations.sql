-- VoltGrid dependency layer 4. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`reservations` (
    `reservation_id` BIGINT UNSIGNED NOT NULL,
    `port_id` INT UNSIGNED NOT NULL,
    `ownership_id` INT UNSIGNED NOT NULL,
    `requested_at` DATETIME(6) NOT NULL,
    `booked_from` DATETIME(6) NOT NULL,
    `booked_until` DATETIME(6) NOT NULL,
    `booking_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `closed_at` DATETIME(6) NULL DEFAULT NULL,
    `close_reason` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
    PRIMARY KEY (`reservation_id`),
    KEY `ix_reservations_port_id` (`port_id`),
    KEY `ix_reservations_ownership_id` (`ownership_id`),
    CONSTRAINT `fk_reservations_port_id` FOREIGN KEY (`port_id`)
        REFERENCES `voltgrid`.`charging_ports` (`port_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_reservations_ownership_id` FOREIGN KEY (`ownership_id`)
        REFERENCES `voltgrid`.`vehicle_ownerships` (`ownership_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_reservations_reservation_id` CHECK (`reservation_id` > 0),
    CONSTRAINT `ck_reservations_port_id` CHECK (`port_id` > 0),
    CONSTRAINT `ck_reservations_ownership_id` CHECK (`ownership_id` > 0),
    CONSTRAINT `ck_reservations_booking_state` CHECK (CAST(`booking_state` AS BINARY) IN ('confirmed', 'rejected', 'canceled', 'expired', 'fulfilled')),
    CONSTRAINT `ck_reservations_close_reason` CHECK (LENGTH(`close_reason`) > 0),
    CONSTRAINT `ck_reservations_window` CHECK (TIMESTAMPDIFF(MICROSECOND, `booked_from`, `booked_until`) BETWEEN 1800000000 AND 7200000000 AND TIMESTAMPDIFF(MICROSECOND, `requested_at`, `booked_from`) BETWEEN 0 AND 604800000000),
    CONSTRAINT `ck_reservations_terminal` CHECK (((`booking_state` = 'confirmed' AND `closed_at` IS NULL) OR (`booking_state` <> 'confirmed' AND `closed_at` IS NOT NULL AND `closed_at` >= `requested_at`)))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
