-- VoltGrid dependency layer 2. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`vehicle_model_connectors` (
    `model_id` INT UNSIGNED NOT NULL,
    `connector_type_id` INT UNSIGNED NOT NULL,
    `limit_kw` DECIMAL(8,3) NULL DEFAULT NULL,
    PRIMARY KEY (`model_id`, `connector_type_id`),
    KEY `ix_vehicle_model_connectors_connector_type_id` (`connector_type_id`),
    CONSTRAINT `fk_vehicle_model_connectors_model_id` FOREIGN KEY (`model_id`)
        REFERENCES `voltgrid`.`vehicle_models` (`model_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_vehicle_model_connectors_connector_type_id` FOREIGN KEY (`connector_type_id`)
        REFERENCES `voltgrid`.`connector_types` (`connector_type_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_vehicle_model_connectors_model_id` CHECK (`model_id` > 0),
    CONSTRAINT `ck_vehicle_model_connectors_connector_type_id` CHECK (`connector_type_id` > 0),
    CONSTRAINT `ck_vehicle_model_connectors_limit_kw` CHECK (`limit_kw` > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
