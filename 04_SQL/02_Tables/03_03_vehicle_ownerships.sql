-- VoltGrid dependency layer 3. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`vehicle_ownerships` (
    `ownership_id` INT UNSIGNED NOT NULL,
    `vehicle_id` INT UNSIGNED NOT NULL,
    `user_id` INT UNSIGNED NOT NULL,
    `valid_from` DATETIME(6) NOT NULL,
    `valid_to` DATETIME(6) NULL DEFAULT NULL,
    PRIMARY KEY (`ownership_id`),
    UNIQUE KEY `uq_vehicle_ownerships_vehicle_id_valid_from` (`vehicle_id`, `valid_from`),
    KEY `ix_vehicle_ownerships_user_id` (`user_id`),
    CONSTRAINT `fk_vehicle_ownerships_vehicle_id` FOREIGN KEY (`vehicle_id`)
        REFERENCES `voltgrid`.`vehicles` (`vehicle_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_vehicle_ownerships_user_id` FOREIGN KEY (`user_id`)
        REFERENCES `voltgrid`.`users` (`user_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_vehicle_ownerships_ownership_id` CHECK (`ownership_id` > 0),
    CONSTRAINT `ck_vehicle_ownerships_vehicle_id` CHECK (`vehicle_id` > 0),
    CONSTRAINT `ck_vehicle_ownerships_user_id` CHECK (`user_id` > 0),
    CONSTRAINT `ck_vehicle_ownerships_ordered_interval` CHECK (`valid_to` IS NULL OR `valid_to` > `valid_from`)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
