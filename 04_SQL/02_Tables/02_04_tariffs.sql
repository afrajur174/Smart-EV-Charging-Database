-- VoltGrid dependency layer 2. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`tariffs` (
    `tariff_id` INT UNSIGNED NOT NULL,
    `operator_id` INT UNSIGNED NOT NULL,
    `connector_type_id` INT UNSIGNED NOT NULL,
    `name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`tariff_id`),
    UNIQUE KEY `uq_tariffs_operator_id_connector_type_id` (`operator_id`, `connector_type_id`),
    KEY `ix_tariffs_connector_type_id` (`connector_type_id`),
    CONSTRAINT `fk_tariffs_operator_id` FOREIGN KEY (`operator_id`)
        REFERENCES `voltgrid`.`operators` (`operator_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_tariffs_connector_type_id` FOREIGN KEY (`connector_type_id`)
        REFERENCES `voltgrid`.`connector_types` (`connector_type_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_tariffs_tariff_id` CHECK (`tariff_id` > 0),
    CONSTRAINT `ck_tariffs_operator_id` CHECK (`operator_id` > 0),
    CONSTRAINT `ck_tariffs_connector_type_id` CHECK (`connector_type_id` > 0),
    CONSTRAINT `ck_tariffs_name` CHECK (LENGTH(`name`) > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
