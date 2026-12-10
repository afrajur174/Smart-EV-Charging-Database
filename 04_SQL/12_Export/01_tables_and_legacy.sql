-- Fresh, separately authorized VoltGrid restore target only.
USE voltgrid;
SET SESSION time_zone = '+00:00';
SET SESSION sql_mode = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- Source 04_SQL/02_Tables/01_01_regions.sql
-- VoltGrid dependency layer 1. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`regions` (
    `region_id` INT UNSIGNED NOT NULL,
    `region_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`region_id`),
    UNIQUE KEY `uq_regions_region_code` (`region_code`),
    CONSTRAINT `ck_regions_region_id` CHECK (`region_id` > 0),
    CONSTRAINT `ck_regions_region_code` CHECK (CHAR_LENGTH(`region_code`) > 0 AND NOT REGEXP_LIKE(`region_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_regions_name` CHECK (LENGTH(`name`) > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/01_02_operators.sql
-- VoltGrid dependency layer 1. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`operators` (
    `operator_id` INT UNSIGNED NOT NULL,
    `operator_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`operator_id`),
    UNIQUE KEY `uq_operators_operator_code` (`operator_code`),
    CONSTRAINT `ck_operators_operator_id` CHECK (`operator_id` > 0),
    CONSTRAINT `ck_operators_operator_code` CHECK (CHAR_LENGTH(`operator_code`) > 0 AND NOT REGEXP_LIKE(`operator_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_operators_name` CHECK (LENGTH(`name`) > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/01_03_connector_types.sql
-- VoltGrid dependency layer 1. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`connector_types` (
    `connector_type_id` INT UNSIGNED NOT NULL,
    `connector_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `mode` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`connector_type_id`),
    UNIQUE KEY `uq_connector_types_connector_code` (`connector_code`),
    CONSTRAINT `ck_connector_types_connector_type_id` CHECK (`connector_type_id` > 0),
    CONSTRAINT `ck_connector_types_connector_code` CHECK (CHAR_LENGTH(`connector_code`) > 0 AND NOT REGEXP_LIKE(`connector_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_connector_types_mode` CHECK (CAST(`mode` AS BINARY) IN ('ac', 'dc')),
    CONSTRAINT `ck_connector_types_name` CHECK (LENGTH(`name`) > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/01_04_users.sql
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


-- Source 04_SQL/02_Tables/01_05_vehicle_models.sql
-- VoltGrid dependency layer 1. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`vehicle_models` (
    `model_id` INT UNSIGNED NOT NULL,
    `model_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    `capacity_kwh` DECIMAL(12,3) NULL DEFAULT NULL,
    PRIMARY KEY (`model_id`),
    UNIQUE KEY `uq_vehicle_models_model_code` (`model_code`),
    CONSTRAINT `ck_vehicle_models_model_id` CHECK (`model_id` > 0),
    CONSTRAINT `ck_vehicle_models_model_code` CHECK (CHAR_LENGTH(`model_code`) > 0 AND NOT REGEXP_LIKE(`model_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_vehicle_models_name` CHECK (LENGTH(`name`) > 0),
    CONSTRAINT `ck_vehicle_models_capacity_kwh` CHECK (`capacity_kwh` > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/01_06_payment_methods.sql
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


-- Source 04_SQL/02_Tables/01_07_audit_logs.sql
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


-- Source 04_SQL/02_Tables/01_08_operation_requests.sql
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


-- Source 04_SQL/02_Tables/02_01_stations.sql
-- VoltGrid dependency layer 2. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`stations` (
    `station_id` INT UNSIGNED NOT NULL,
    `station_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `region_id` INT UNSIGNED NOT NULL,
    `operator_id` INT UNSIGNED NOT NULL,
    `name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    `location_label` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    `commissioned_at` DATETIME(6) NULL DEFAULT NULL,
    PRIMARY KEY (`station_id`),
    UNIQUE KEY `uq_stations_station_code` (`station_code`),
    KEY `ix_stations_region_id` (`region_id`),
    KEY `ix_stations_operator_id` (`operator_id`),
    CONSTRAINT `fk_stations_region_id` FOREIGN KEY (`region_id`)
        REFERENCES `voltgrid`.`regions` (`region_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_stations_operator_id` FOREIGN KEY (`operator_id`)
        REFERENCES `voltgrid`.`operators` (`operator_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_stations_station_id` CHECK (`station_id` > 0),
    CONSTRAINT `ck_stations_station_code` CHECK (CHAR_LENGTH(`station_code`) > 0 AND NOT REGEXP_LIKE(`station_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_stations_region_id` CHECK (`region_id` > 0),
    CONSTRAINT `ck_stations_operator_id` CHECK (`operator_id` > 0),
    CONSTRAINT `ck_stations_name` CHECK (LENGTH(`name`) > 0),
    CONSTRAINT `ck_stations_location_label` CHECK (LENGTH(`location_label`) > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/02_02_vehicle_model_connectors.sql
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


-- Source 04_SQL/02_Tables/02_03_vehicles.sql
-- VoltGrid dependency layer 2. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`vehicles` (
    `vehicle_id` INT UNSIGNED NOT NULL,
    `vehicle_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `model_id` INT UNSIGNED NOT NULL,
    `registered_at` DATETIME(6) NOT NULL,
    PRIMARY KEY (`vehicle_id`),
    UNIQUE KEY `uq_vehicles_vehicle_code` (`vehicle_code`),
    KEY `ix_vehicles_model_id` (`model_id`),
    CONSTRAINT `fk_vehicles_model_id` FOREIGN KEY (`model_id`)
        REFERENCES `voltgrid`.`vehicle_models` (`model_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_vehicles_vehicle_id` CHECK (`vehicle_id` > 0),
    CONSTRAINT `ck_vehicles_vehicle_code` CHECK (CHAR_LENGTH(`vehicle_code`) > 0 AND NOT REGEXP_LIKE(`vehicle_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_vehicles_model_id` CHECK (`model_id` > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/02_04_tariffs.sql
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


-- Source 04_SQL/02_Tables/02_05_technicians.sql
-- VoltGrid dependency layer 2. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`technicians` (
    `technician_id` INT UNSIGNED NOT NULL,
    `technician_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `home_region_id` INT UNSIGNED NOT NULL,
    `display_name` VARCHAR(96) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    `active` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    PRIMARY KEY (`technician_id`),
    UNIQUE KEY `uq_technicians_technician_code` (`technician_code`),
    KEY `ix_technicians_home_region_id` (`home_region_id`),
    CONSTRAINT `fk_technicians_home_region_id` FOREIGN KEY (`home_region_id`)
        REFERENCES `voltgrid`.`regions` (`region_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_technicians_technician_id` CHECK (`technician_id` > 0),
    CONSTRAINT `ck_technicians_technician_code` CHECK (CHAR_LENGTH(`technician_code`) > 0 AND NOT REGEXP_LIKE(`technician_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_technicians_home_region_id` CHECK (`home_region_id` > 0),
    CONSTRAINT `ck_technicians_display_name` CHECK (LENGTH(`display_name`) > 0),
    CONSTRAINT `ck_technicians_active` CHECK (`active` IN (0, 1))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/03_01_charging_ports.sql
-- VoltGrid dependency layer 3. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`charging_ports` (
    `port_id` INT UNSIGNED NOT NULL,
    `station_id` INT UNSIGNED NOT NULL,
    `port_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `connector_type_id` INT UNSIGNED NOT NULL,
    `rated_kw` DECIMAL(8,3) NOT NULL,
    `commissioned_at` DATETIME(6) NULL DEFAULT NULL,
    PRIMARY KEY (`port_id`),
    UNIQUE KEY `uq_charging_ports_station_id_port_code` (`station_id`, `port_code`),
    KEY `ix_charging_ports_connector_type_id` (`connector_type_id`),
    CONSTRAINT `fk_charging_ports_station_id` FOREIGN KEY (`station_id`)
        REFERENCES `voltgrid`.`stations` (`station_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_charging_ports_connector_type_id` FOREIGN KEY (`connector_type_id`)
        REFERENCES `voltgrid`.`connector_types` (`connector_type_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_charging_ports_port_id` CHECK (`port_id` > 0),
    CONSTRAINT `ck_charging_ports_station_id` CHECK (`station_id` > 0),
    CONSTRAINT `ck_charging_ports_port_code` CHECK (CHAR_LENGTH(`port_code`) > 0 AND NOT REGEXP_LIKE(`port_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_charging_ports_connector_type_id` CHECK (`connector_type_id` > 0),
    CONSTRAINT `ck_charging_ports_rated_kw` CHECK (`rated_kw` > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/03_02_station_status_history.sql
-- VoltGrid dependency layer 3. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`station_status_history` (
    `station_id` INT UNSIGNED NOT NULL,
    `effective_from` DATETIME(6) NOT NULL,
    `effective_to` DATETIME(6) NULL DEFAULT NULL,
    `admin_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `reason` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`station_id`, `effective_from`),
    CONSTRAINT `fk_station_status_history_station_id` FOREIGN KEY (`station_id`)
        REFERENCES `voltgrid`.`stations` (`station_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_station_status_history_station_id` CHECK (`station_id` > 0),
    CONSTRAINT `ck_station_status_history_admin_state` CHECK (CAST(`admin_state` AS BINARY) IN ('registered', 'in_service', 'suspended', 'retired')),
    CONSTRAINT `ck_station_status_history_reason` CHECK (LENGTH(`reason`) > 0),
    CONSTRAINT `ck_station_status_history_ordered_interval` CHECK (`effective_to` IS NULL OR `effective_to` > `effective_from`)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/03_03_vehicle_ownerships.sql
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


-- Source 04_SQL/02_Tables/03_04_tariff_versions.sql
-- VoltGrid dependency layer 3. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`tariff_versions` (
    `tariff_version_id` INT UNSIGNED NOT NULL,
    `tariff_id` INT UNSIGNED NOT NULL,
    `effective_from` DATETIME(6) NOT NULL,
    `effective_to` DATETIME(6) NULL DEFAULT NULL,
    `published_at` DATETIME(6) NOT NULL,
    `rate_cny_per_kwh` DECIMAL(10,4) NOT NULL,
    PRIMARY KEY (`tariff_version_id`),
    UNIQUE KEY `uq_tariff_versions_tariff_id_effective_from` (`tariff_id`, `effective_from`),
    CONSTRAINT `fk_tariff_versions_tariff_id` FOREIGN KEY (`tariff_id`)
        REFERENCES `voltgrid`.`tariffs` (`tariff_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_tariff_versions_tariff_version_id` CHECK (`tariff_version_id` > 0),
    CONSTRAINT `ck_tariff_versions_tariff_id` CHECK (`tariff_id` > 0),
    CONSTRAINT `ck_tariff_versions_rate_cny_per_kwh` CHECK (`rate_cny_per_kwh` >= 0),
    CONSTRAINT `ck_tariff_versions_ordered_interval` CHECK (`effective_to` IS NULL OR `effective_to` > `effective_from`)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/04_01_port_status_history.sql
-- VoltGrid dependency layer 4. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`port_status_history` (
    `port_id` INT UNSIGNED NOT NULL,
    `effective_from` DATETIME(6) NOT NULL,
    `effective_to` DATETIME(6) NULL DEFAULT NULL,
    `admin_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `reason` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`port_id`, `effective_from`),
    CONSTRAINT `fk_port_status_history_port_id` FOREIGN KEY (`port_id`)
        REFERENCES `voltgrid`.`charging_ports` (`port_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_port_status_history_port_id` CHECK (`port_id` > 0),
    CONSTRAINT `ck_port_status_history_admin_state` CHECK (CAST(`admin_state` AS BINARY) IN ('registered', 'in_service', 'suspended', 'retired')),
    CONSTRAINT `ck_port_status_history_reason` CHECK (LENGTH(`reason`) > 0),
    CONSTRAINT `ck_port_status_history_ordered_interval` CHECK (`effective_to` IS NULL OR `effective_to` > `effective_from`)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/04_02_reservations.sql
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


-- Source 04_SQL/02_Tables/04_03_fault_events.sql
-- VoltGrid dependency layer 4. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`fault_events` (
    `fault_id` BIGINT UNSIGNED NOT NULL,
    `station_id` INT UNSIGNED NULL DEFAULT NULL,
    `port_id` INT UNSIGNED NULL DEFAULT NULL,
    `occurred_at` DATETIME(6) NULL DEFAULT NULL,
    `detected_at` DATETIME(6) NOT NULL,
    `detected_class` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `fault_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `cleared_at` DATETIME(6) NULL DEFAULT NULL,
    `description` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`fault_id`),
    KEY `ix_fault_events_station_id` (`station_id`),
    KEY `ix_fault_events_port_id` (`port_id`),
    CONSTRAINT `fk_fault_events_station_id` FOREIGN KEY (`station_id`)
        REFERENCES `voltgrid`.`stations` (`station_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_fault_events_port_id` FOREIGN KEY (`port_id`)
        REFERENCES `voltgrid`.`charging_ports` (`port_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_fault_events_fault_id` CHECK (`fault_id` > 0),
    CONSTRAINT `ck_fault_events_station_id` CHECK (`station_id` > 0),
    CONSTRAINT `ck_fault_events_port_id` CHECK (`port_id` > 0),
    CONSTRAINT `ck_fault_events_detected_class` CHECK (CAST(`detected_class` AS BINARY) IN ('nonblocking', 'blocking', 'critical')),
    CONSTRAINT `ck_fault_events_fault_state` CHECK (CAST(`fault_state` AS BINARY) IN ('detected', 'acknowledged', 'cleared')),
    CONSTRAINT `ck_fault_events_description` CHECK (LENGTH(`description`) > 0),
    CONSTRAINT `ck_fault_events_one_target` CHECK ((`station_id` IS NULL) <> (`port_id` IS NULL)),
    CONSTRAINT `ck_fault_events_clearance` CHECK (((`fault_state` = 'cleared' AND `cleared_at` IS NOT NULL AND `cleared_at` >= `detected_at`) OR (`fault_state` <> 'cleared' AND `cleared_at` IS NULL)))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/05_01_maintenance_tasks.sql
-- VoltGrid dependency layer 5. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`maintenance_tasks` (
    `task_id` BIGINT UNSIGNED NOT NULL,
    `station_id` INT UNSIGNED NULL DEFAULT NULL,
    `port_id` INT UNSIGNED NULL DEFAULT NULL,
    `technician_id` INT UNSIGNED NULL DEFAULT NULL,
    `fault_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `task_kind` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `task_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `planned_from` DATETIME(6) NOT NULL,
    `planned_until` DATETIME(6) NOT NULL,
    `started_at` DATETIME(6) NULL DEFAULT NULL,
    `ended_at` DATETIME(6) NULL DEFAULT NULL,
    `outcome` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
    PRIMARY KEY (`task_id`),
    KEY `ix_maintenance_tasks_station_id` (`station_id`),
    KEY `ix_maintenance_tasks_port_id` (`port_id`),
    KEY `ix_maintenance_tasks_technician_id` (`technician_id`),
    KEY `ix_maintenance_tasks_fault_id` (`fault_id`),
    CONSTRAINT `fk_maintenance_tasks_station_id` FOREIGN KEY (`station_id`)
        REFERENCES `voltgrid`.`stations` (`station_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_maintenance_tasks_port_id` FOREIGN KEY (`port_id`)
        REFERENCES `voltgrid`.`charging_ports` (`port_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_maintenance_tasks_technician_id` FOREIGN KEY (`technician_id`)
        REFERENCES `voltgrid`.`technicians` (`technician_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_maintenance_tasks_fault_id` FOREIGN KEY (`fault_id`)
        REFERENCES `voltgrid`.`fault_events` (`fault_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_maintenance_tasks_task_id` CHECK (`task_id` > 0),
    CONSTRAINT `ck_maintenance_tasks_station_id` CHECK (`station_id` > 0),
    CONSTRAINT `ck_maintenance_tasks_port_id` CHECK (`port_id` > 0),
    CONSTRAINT `ck_maintenance_tasks_technician_id` CHECK (`technician_id` > 0),
    CONSTRAINT `ck_maintenance_tasks_fault_id` CHECK (`fault_id` > 0),
    CONSTRAINT `ck_maintenance_tasks_task_kind` CHECK (CAST(`task_kind` AS BINARY) IN ('preventive', 'corrective')),
    CONSTRAINT `ck_maintenance_tasks_task_state` CHECK (CAST(`task_state` AS BINARY) IN ('planned', 'in_progress', 'completed', 'aborted', 'canceled')),
    CONSTRAINT `ck_maintenance_tasks_outcome` CHECK (LENGTH(`outcome`) > 0),
    CONSTRAINT `ck_maintenance_tasks_one_target` CHECK ((`station_id` IS NULL) <> (`port_id` IS NULL)),
    CONSTRAINT `ck_maintenance_tasks_planned_interval` CHECK (`planned_until` > `planned_from`),
    CONSTRAINT `ck_maintenance_tasks_corrective_fault` CHECK (`task_kind` <> 'corrective' OR `fault_id` IS NOT NULL),
    CONSTRAINT `ck_maintenance_tasks_state_times` CHECK (((`task_state` IN ('planned', 'canceled') AND `started_at` IS NULL AND `ended_at` IS NULL) OR (`task_state` = 'in_progress' AND `technician_id` IS NOT NULL AND `started_at` IS NOT NULL AND `ended_at` IS NULL) OR (`task_state` IN ('completed', 'aborted') AND `technician_id` IS NOT NULL AND `started_at` IS NOT NULL AND `ended_at` IS NOT NULL AND `ended_at` >= `started_at`)))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/05_02_fault_blocks.sql
-- VoltGrid dependency layer 5. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`fault_blocks` (
    `fault_id` BIGINT UNSIGNED NOT NULL,
    `block_from` DATETIME(6) NOT NULL,
    `block_until` DATETIME(6) NULL DEFAULT NULL,
    `block_kind` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    PRIMARY KEY (`fault_id`, `block_from`),
    CONSTRAINT `fk_fault_blocks_fault_id` FOREIGN KEY (`fault_id`)
        REFERENCES `voltgrid`.`fault_events` (`fault_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_fault_blocks_fault_id` CHECK (`fault_id` > 0),
    CONSTRAINT `ck_fault_blocks_block_kind` CHECK (CAST(`block_kind` AS BINARY) IN ('blocking', 'critical')),
    CONSTRAINT `ck_fault_blocks_ordered_interval` CHECK (`block_until` IS NULL OR `block_until` > `block_from`)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/05_03_charging_sessions.sql
-- VoltGrid dependency layer 5. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`charging_sessions` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `port_id` INT UNSIGNED NOT NULL,
    `ownership_id` INT UNSIGNED NOT NULL,
    `reservation_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `tariff_version_id` INT UNSIGNED NULL DEFAULT NULL,
    `primary_fault_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `session_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `initiated_at` DATETIME(6) NOT NULL,
    `started_at` DATETIME(6) NULL DEFAULT NULL,
    `terminal_at` DATETIME(6) NULL DEFAULT NULL,
    `authorized_until` DATETIME(6) NULL DEFAULT NULL,
    `meter_identity` VARBINARY(96) NULL DEFAULT NULL,
    `end_reason` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
    PRIMARY KEY (`session_id`),
    UNIQUE KEY `uq_charging_sessions_reservation_id` (`reservation_id`),
    KEY `ix_charging_sessions_port_id` (`port_id`),
    KEY `ix_charging_sessions_ownership_id` (`ownership_id`),
    KEY `ix_charging_sessions_tariff_version_id` (`tariff_version_id`),
    KEY `ix_charging_sessions_primary_fault_id` (`primary_fault_id`),
    CONSTRAINT `fk_charging_sessions_port_id` FOREIGN KEY (`port_id`)
        REFERENCES `voltgrid`.`charging_ports` (`port_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_charging_sessions_ownership_id` FOREIGN KEY (`ownership_id`)
        REFERENCES `voltgrid`.`vehicle_ownerships` (`ownership_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_charging_sessions_reservation_id` FOREIGN KEY (`reservation_id`)
        REFERENCES `voltgrid`.`reservations` (`reservation_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_charging_sessions_tariff_version_id` FOREIGN KEY (`tariff_version_id`)
        REFERENCES `voltgrid`.`tariff_versions` (`tariff_version_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_charging_sessions_primary_fault_id` FOREIGN KEY (`primary_fault_id`)
        REFERENCES `voltgrid`.`fault_events` (`fault_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_charging_sessions_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_charging_sessions_port_id` CHECK (`port_id` > 0),
    CONSTRAINT `ck_charging_sessions_ownership_id` CHECK (`ownership_id` > 0),
    CONSTRAINT `ck_charging_sessions_reservation_id` CHECK (`reservation_id` > 0),
    CONSTRAINT `ck_charging_sessions_tariff_version_id` CHECK (`tariff_version_id` > 0),
    CONSTRAINT `ck_charging_sessions_primary_fault_id` CHECK (`primary_fault_id` > 0),
    CONSTRAINT `ck_charging_sessions_session_state` CHECK (CAST(`session_state` AS BINARY) IN ('initiated', 'charging', 'completed', 'interrupted', 'failed', 'canceled')),
    CONSTRAINT `ck_charging_sessions_meter_identity` CHECK (LENGTH(`meter_identity`) > 0),
    CONSTRAINT `ck_charging_sessions_end_reason` CHECK (LENGTH(`end_reason`) > 0),
    CONSTRAINT `ck_charging_sessions_precharge` CHECK ((`session_state` NOT IN ('initiated', 'failed', 'canceled')) OR (`started_at` IS NULL AND `authorized_until` IS NULL AND `meter_identity` IS NULL AND `tariff_version_id` IS NULL AND `reservation_id` IS NULL)),
    CONSTRAINT `ck_charging_sessions_charging_times` CHECK ((`session_state` NOT IN ('charging', 'completed', 'interrupted')) OR (`started_at` IS NOT NULL AND `started_at` >= `initiated_at` AND TIMESTAMPDIFF(MICROSECOND, `initiated_at`, `started_at`) < 120000000 AND `authorized_until` IS NOT NULL AND `authorized_until` > `started_at` AND `meter_identity` IS NOT NULL AND `tariff_version_id` IS NOT NULL)),
    CONSTRAINT `ck_charging_sessions_terminal` CHECK (((`session_state` IN ('initiated', 'charging') AND `terminal_at` IS NULL) OR (`session_state` IN ('failed', 'canceled') AND `terminal_at` IS NOT NULL AND `terminal_at` >= `initiated_at`) OR (`session_state` IN ('completed', 'interrupted') AND `terminal_at` IS NOT NULL AND `started_at` IS NOT NULL AND `terminal_at` BETWEEN `started_at` AND `authorized_until`))),
    CONSTRAINT `ck_charging_sessions_fault_state` CHECK (`primary_fault_id` IS NULL OR `session_state` = 'interrupted')
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/06_01_meter_segments.sql
-- VoltGrid dependency layer 6. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`meter_segments` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `segment_no` SMALLINT UNSIGNED NOT NULL,
    `effective_from` DATETIME(6) NOT NULL,
    `evidence_ref` VARBINARY(96) NULL DEFAULT NULL,
    PRIMARY KEY (`session_id`, `segment_no`),
    CONSTRAINT `fk_meter_segments_session_id` FOREIGN KEY (`session_id`)
        REFERENCES `voltgrid`.`charging_sessions` (`session_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_meter_segments_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_meter_segments_segment_no` CHECK (`segment_no` > 0),
    CONSTRAINT `ck_meter_segments_evidence_ref` CHECK (LENGTH(`evidence_ref`) > 0),
    CONSTRAINT `ck_meter_segments_reset_evidence` CHECK (`segment_no` = 1 OR `evidence_ref` IS NOT NULL)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/06_02_session_energy_assessments.sql
-- VoltGrid dependency layer 6. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`session_energy_assessments` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `revision` INT UNSIGNED NOT NULL,
    `validation_state` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `evidence_cutoff` DATETIME(6) NOT NULL,
    `accepted_kwh` DECIMAL(12,3) NULL DEFAULT NULL,
    `reviewed_at` DATETIME(6) NULL DEFAULT NULL,
    `reviewer_ref` VARBINARY(96) NULL DEFAULT NULL,
    `method_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    PRIMARY KEY (`session_id`, `revision`),
    CONSTRAINT `fk_session_energy_assessments_session_id` FOREIGN KEY (`session_id`)
        REFERENCES `voltgrid`.`charging_sessions` (`session_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_session_energy_assessments_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_session_energy_assessments_revision` CHECK (`revision` > 0),
    CONSTRAINT `ck_session_energy_assessments_validation_state` CHECK (CAST(`validation_state` AS BINARY) IN ('under_review', 'accepted', 'rejected', 'superseded')),
    CONSTRAINT `ck_session_energy_assessments_accepted_kwh` CHECK (`accepted_kwh` >= 0),
    CONSTRAINT `ck_session_energy_assessments_reviewer_ref` CHECK (LENGTH(`reviewer_ref`) > 0),
    CONSTRAINT `ck_session_energy_assessments_method_code` CHECK (CHAR_LENGTH(`method_code`) > 0 AND NOT REGEXP_LIKE(`method_code`, '[^A-Z0-9_]', 'c')),
    CONSTRAINT `ck_session_energy_assessments_accepted_evidence` CHECK (`validation_state` NOT IN ('accepted', 'superseded') OR (`accepted_kwh` IS NOT NULL AND `reviewed_at` IS NOT NULL AND `reviewer_ref` IS NOT NULL)),
    CONSTRAINT `ck_session_energy_assessments_review_order` CHECK (`reviewed_at` IS NULL OR `reviewed_at` >= `evidence_cutoff`)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/07_01_session_energy_records.sql
-- VoltGrid dependency layer 7. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`session_energy_records` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `reading_no` INT UNSIGNED NOT NULL,
    `event_token` VARBINARY(96) NOT NULL,
    `segment_no` SMALLINT UNSIGNED NULL DEFAULT NULL,
    `observed_meter` VARBINARY(96) NOT NULL,
    `observed_at` DATETIME(6) NOT NULL,
    `received_at` DATETIME(6) NOT NULL,
    `cumulative_kwh` DECIMAL(16,3) NOT NULL,
    PRIMARY KEY (`session_id`, `reading_no`),
    UNIQUE KEY `uq_session_energy_records_session_id_event_token` (`session_id`, `event_token`),
    KEY `ix_session_energy_records_session_id_segment_no` (`session_id`, `segment_no`),
    CONSTRAINT `fk_session_energy_records_session_id` FOREIGN KEY (`session_id`)
        REFERENCES `voltgrid`.`charging_sessions` (`session_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_session_energy_records_session_id_segment_no` FOREIGN KEY (`session_id`, `segment_no`)
        REFERENCES `voltgrid`.`meter_segments` (`session_id`, `segment_no`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_session_energy_records_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_session_energy_records_reading_no` CHECK (`reading_no` > 0),
    CONSTRAINT `ck_session_energy_records_event_token` CHECK (LENGTH(`event_token`) > 0),
    CONSTRAINT `ck_session_energy_records_segment_no` CHECK (`segment_no` > 0),
    CONSTRAINT `ck_session_energy_records_observed_meter` CHECK (LENGTH(`observed_meter`) > 0),
    CONSTRAINT `ck_session_energy_records_cumulative_kwh` CHECK (`cumulative_kwh` >= 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/07_02_session_charges.sql
-- VoltGrid dependency layer 7. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`session_charges` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `assessment_revision` INT UNSIGNED NOT NULL,
    `billed_kwh` DECIMAL(12,3) NOT NULL,
    `applied_rate` DECIMAL(10,4) NOT NULL,
    `rounding_code` VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'HALF_UP_2',
    `amount_cny` DECIMAL(14,2) NOT NULL,
    `issued_at` DATETIME(6) NOT NULL,
    PRIMARY KEY (`session_id`),
    KEY `ix_session_charges_session_id_assessment_revision` (`session_id`, `assessment_revision`),
    CONSTRAINT `fk_session_charges_session_id_assessment_revision` FOREIGN KEY (`session_id`, `assessment_revision`)
        REFERENCES `voltgrid`.`session_energy_assessments` (`session_id`, `revision`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_session_charges_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_session_charges_assessment_revision` CHECK (`assessment_revision` > 0),
    CONSTRAINT `ck_session_charges_billed_kwh` CHECK (`billed_kwh` >= 0),
    CONSTRAINT `ck_session_charges_applied_rate` CHECK (`applied_rate` >= 0),
    CONSTRAINT `ck_session_charges_rounding_code` CHECK (CAST(`rounding_code` AS BINARY) = 'HALF_UP_2'),
    CONSTRAINT `ck_session_charges_amount_cny` CHECK (`amount_cny` >= 0),
    CONSTRAINT `ck_session_charges_billed_amount` CHECK (`amount_cny` = ROUND(`billed_kwh` * `applied_rate`, 2))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/08_01_metering_anomalies.sql
-- VoltGrid dependency layer 8. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`metering_anomalies` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `anomaly_no` INT UNSIGNED NOT NULL,
    `reading_no` INT UNSIGNED NULL DEFAULT NULL,
    `kind` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `material` TINYINT UNSIGNED NOT NULL,
    `expected_at` DATETIME(6) NULL DEFAULT NULL,
    `detected_at` DATETIME(6) NOT NULL,
    `disposition` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'open',
    `evidence` VARCHAR(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
    PRIMARY KEY (`session_id`, `anomaly_no`),
    KEY `ix_metering_anomalies_session_id_reading_no` (`session_id`, `reading_no`),
    CONSTRAINT `fk_metering_anomalies_session_id` FOREIGN KEY (`session_id`)
        REFERENCES `voltgrid`.`charging_sessions` (`session_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_metering_anomalies_session_id_reading_no` FOREIGN KEY (`session_id`, `reading_no`)
        REFERENCES `voltgrid`.`session_energy_records` (`session_id`, `reading_no`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_metering_anomalies_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_metering_anomalies_anomaly_no` CHECK (`anomaly_no` > 0),
    CONSTRAINT `ck_metering_anomalies_reading_no` CHECK (`reading_no` > 0),
    CONSTRAINT `ck_metering_anomalies_kind` CHECK (CAST(`kind` AS BINARY) IN ('missing_start', 'missing_end', 'missing_interior', 'reset', 'negative_delta', 'power_limit', 'meter_mismatch', 'duplicate_conflict', 'late_reading', 'historical_conflict')),
    CONSTRAINT `ck_metering_anomalies_material` CHECK (`material` IN (0, 1)),
    CONSTRAINT `ck_metering_anomalies_disposition` CHECK (CAST(`disposition` AS BINARY) IN ('open', 'accepted_evidence', 'rejected_evidence', 'reconciled')),
    CONSTRAINT `ck_metering_anomalies_evidence` CHECK (LENGTH(`evidence`) > 0)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/08_02_assessment_readings.sql
-- VoltGrid dependency layer 8. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`assessment_readings` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `revision` INT UNSIGNED NOT NULL,
    `reading_no` INT UNSIGNED NOT NULL,
    `role` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    PRIMARY KEY (`session_id`, `revision`, `reading_no`),
    KEY `ix_assessment_readings_session_id_reading_no` (`session_id`, `reading_no`),
    CONSTRAINT `fk_assessment_readings_session_id_revision` FOREIGN KEY (`session_id`, `revision`)
        REFERENCES `voltgrid`.`session_energy_assessments` (`session_id`, `revision`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_assessment_readings_session_id_reading_no` FOREIGN KEY (`session_id`, `reading_no`)
        REFERENCES `voltgrid`.`session_energy_records` (`session_id`, `reading_no`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_assessment_readings_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_assessment_readings_revision` CHECK (`revision` > 0),
    CONSTRAINT `ck_assessment_readings_reading_no` CHECK (`reading_no` > 0),
    CONSTRAINT `ck_assessment_readings_role` CHECK (CAST(`role` AS BINARY) IN ('start', 'interior', 'end'))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/08_03_payments.sql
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


-- Source 04_SQL/02_Tables/09_01_assessment_anomalies.sql
-- VoltGrid dependency layer 9. Phase 5.2 execution requires owner approval.
CREATE TABLE `voltgrid`.`assessment_anomalies` (
    `session_id` BIGINT UNSIGNED NOT NULL,
    `revision` INT UNSIGNED NOT NULL,
    `anomaly_no` INT UNSIGNED NOT NULL,
    `disposition_snapshot` VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `material_snapshot` TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (`session_id`, `revision`, `anomaly_no`),
    KEY `ix_assessment_anomalies_session_id_anomaly_no` (`session_id`, `anomaly_no`),
    CONSTRAINT `fk_assessment_anomalies_session_id_revision` FOREIGN KEY (`session_id`, `revision`)
        REFERENCES `voltgrid`.`session_energy_assessments` (`session_id`, `revision`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `fk_assessment_anomalies_session_id_anomaly_no` FOREIGN KEY (`session_id`, `anomaly_no`)
        REFERENCES `voltgrid`.`metering_anomalies` (`session_id`, `anomaly_no`) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT `ck_assessment_anomalies_session_id` CHECK (`session_id` > 0),
    CONSTRAINT `ck_assessment_anomalies_revision` CHECK (`revision` > 0),
    CONSTRAINT `ck_assessment_anomalies_anomaly_no` CHECK (`anomaly_no` > 0),
    CONSTRAINT `ck_assessment_anomalies_disposition_snapshot` CHECK (CAST(`disposition_snapshot` AS BINARY) IN ('open', 'accepted_evidence', 'rejected_evidence', 'reconciled')),
    CONSTRAINT `ck_assessment_anomalies_material_snapshot` CHECK (`material_snapshot` IN (0, 1))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;


-- Source 04_SQL/02_Tables/09_02_refunds.sql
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


-- Source 04_SQL/04_Stored_Procedures/010_receipts_and_audit.sql
DELIMITER $$

-- A claim is private to its owning transaction. A committed receipt is immutable.
CREATE PROCEDURE voltgrid.vg_claim(
    IN p_operation VARCHAR(32), IN p_key VARBINARY(96), IN p_digest BINARY(32),
    OUT p_code VARCHAR(32), OUT p_ref VARBINARY(96), OUT p_at DATETIME(6)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    DECLARE v_digest BINARY(32);
    IF @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;
    INSERT INTO voltgrid.operation_requests
        (operation_code, request_key, input_digest, result_code, decided_at)
    VALUES (p_operation, p_key, p_digest, 'IN_FLIGHT', SYSDATE(6))
    ON DUPLICATE KEY UPDATE decided_at = decided_at;

    SELECT input_digest, result_code, result_ref, decided_at
      INTO v_digest, p_code, p_ref, p_at
      FROM voltgrid.operation_requests
     WHERE operation_code = p_operation AND request_key = p_key
     FOR UPDATE;
    IF NOT (v_digest <=> p_digest) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REQUEST_CONFLICT';
    END IF;
END$$

-- The caller alone owns COMMIT and ROLLBACK.
CREATE PROCEDURE voltgrid.vg_audit(
    IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_target_type VARCHAR(32), IN p_ref VARBINARY(96),
    IN p_operation VARCHAR(32), IN p_key VARBINARY(96), IN p_detail VARCHAR(256),
    IN p_event DATETIME(6)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    IF @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;
    INSERT INTO voltgrid.audit_logs
        (audit_id, actor_type, actor_ref, actor_label, target_type, target_ref,
         action_code, event_at, recorded_at, correlation_key, detail)
    VALUES (UUID_SHORT(), p_actor_type, p_actor, p_actor_type, p_target_type, p_ref,
            p_operation, p_event, SYSDATE(6), p_key, p_detail);
END$$

DELIMITER ;


-- Source 04_SQL/04_Stored_Procedures/020_ownership_and_tariffs.sql
DELIMITER $$

CREATE PROCEDURE voltgrid.vg_transfer_ownership(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_vehicle INT UNSIGNED, IN p_old_user INT UNSIGNED,
    IN p_new_user INT UNSIGNED, IN p_ownership INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'OWNERSHIP_TRANSFER';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_lock BIGINT UNSIGNED;
    DECLARE v_eligible VARCHAR(24);
    DECLARE v_old_ownership INT UNSIGNED;
    DECLARE v_from DATETIME(6);
    DECLARE v_now DATETIME(6);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_vehicle, p_old_user, p_new_user, p_ownership) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_actor_type <> 'administrator' OR p_vehicle IS NULL OR p_vehicle = 0
           OR p_old_user IS NULL OR p_new_user IS NULL OR p_old_user = p_new_user
           OR p_ownership IS NULL OR p_ownership = 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_TRANSFER';
        END IF;
        SELECT user_id INTO v_lock FROM voltgrid.users WHERE user_id = LEAST(p_old_user,p_new_user) FOR UPDATE;
        IF v_lock IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'USER_NOT_FOUND'; END IF;
        SET v_lock = NULL;
        SELECT user_id INTO v_lock FROM voltgrid.users WHERE user_id = GREATEST(p_old_user,p_new_user) FOR UPDATE;
        IF v_lock IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'USER_NOT_FOUND'; END IF;
        SELECT eligibility INTO v_eligible FROM voltgrid.users WHERE user_id = p_new_user;
        IF v_eligible <> 'active' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CUSTOMER_INELIGIBLE'; END IF;
        SET v_lock = NULL;
        SELECT vehicle_id INTO v_lock FROM voltgrid.vehicles WHERE vehicle_id = p_vehicle FOR UPDATE;
        IF v_lock IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'VEHICLE_NOT_FOUND'; END IF;
        SET v_now = SYSDATE(6);
        IF (SELECT COUNT(*) FROM voltgrid.vehicle_ownerships WHERE vehicle_id = p_vehicle
            AND valid_from <= v_now AND (valid_to IS NULL OR valid_to > v_now)) <> 1 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'OWNERSHIP_NOT_EXCLUSIVE';
        END IF;
        SELECT ownership_id, valid_from INTO v_old_ownership,v_from
          FROM voltgrid.vehicle_ownerships WHERE vehicle_id = p_vehicle AND user_id = p_old_user
           AND valid_to IS NULL AND valid_from < v_now FOR UPDATE;
        IF v_old_ownership IS NULL OR EXISTS (SELECT 1 FROM voltgrid.vehicle_ownerships
            WHERE vehicle_id = p_vehicle AND ownership_id <> v_old_ownership AND (valid_to IS NULL OR valid_to > v_now))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'OWNERSHIP_CONFLICT'; END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.charging_sessions s JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
                   WHERE o.vehicle_id = p_vehicle AND
                     (s.session_state = 'charging' OR
                      (s.session_state = 'initiated' AND v_now < s.initiated_at + INTERVAL 2 MINUTE)))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'VEHICLE_CLAIMED'; END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
                   WHERE o.vehicle_id = p_vehicle AND r.booking_state = 'confirmed'
                     AND r.booked_until > v_now AND r.booked_from + INTERVAL 15 MINUTE > v_now)
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BOOKING_CONFLICT'; END IF;
        UPDATE voltgrid.vehicle_ownerships SET valid_to = v_now WHERE ownership_id = v_old_ownership;
        INSERT INTO voltgrid.vehicle_ownerships (ownership_id,vehicle_id,user_id,valid_from,valid_to)
        VALUES (p_ownership,p_vehicle,p_new_user,v_now,NULL);
        SET v_ref = p_ownership;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'OWNERSHIP', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

CREATE PROCEDURE voltgrid.vg_publish_tariff(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_family INT UNSIGNED, IN p_version INT UNSIGNED,
    IN p_from DATETIME(6), IN p_to DATETIME(6), IN p_rate VARCHAR(32) CHARACTER SET ascii
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'TARIFF_PUBLISH';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_family INT UNSIGNED;
    DECLARE v_previous INT UNSIGNED;
    DECLARE v_now DATETIME(6);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_family, p_version, p_from, p_to, p_rate) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_actor_type <> 'administrator' OR p_family IS NULL OR p_family = 0
           OR p_version IS NULL OR p_version = 0 OR p_from IS NULL OR (p_to IS NOT NULL AND p_to <= p_from)
           OR p_rate IS NULL OR NOT REGEXP_LIKE(p_rate,'^[0-9]{1,6}([.][0-9]{1,4})?$','c')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_TARIFF'; END IF;
        SELECT tariff_id INTO v_family FROM voltgrid.tariffs WHERE tariff_id = p_family FOR UPDATE;
        IF v_family IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARIFF_NOT_FOUND'; END IF;
        SET v_now = SYSDATE(6);
        IF p_from < v_now THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARIFF_BACKDATED'; END IF;
        SELECT tariff_version_id INTO v_previous FROM voltgrid.tariff_versions
         WHERE tariff_id = p_family AND effective_to IS NULL AND effective_from < p_from FOR UPDATE;
        IF EXISTS (SELECT 1 FROM voltgrid.tariff_versions
            WHERE tariff_id = p_family AND (v_previous IS NULL OR tariff_version_id <> v_previous)
              AND (p_to IS NULL OR effective_from < p_to) AND (effective_to IS NULL OR effective_to > p_from))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARIFF_OVERLAP'; END IF;
        IF v_previous IS NOT NULL THEN
            IF EXISTS (SELECT 1 FROM voltgrid.charging_sessions
                       WHERE tariff_version_id = v_previous AND started_at >= p_from)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARIFF_ALREADY_BOUND'; END IF;
            UPDATE voltgrid.tariff_versions SET effective_to = p_from WHERE tariff_version_id = v_previous;
        END IF;
        INSERT INTO voltgrid.tariff_versions
            (tariff_version_id,tariff_id,effective_from,effective_to,published_at,rate_cny_per_kwh)
        VALUES (p_version,p_family,p_from,p_to,v_now,CAST(p_rate AS DECIMAL(10,4)));
        SET v_ref = p_version;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'TARIFF_VERSION', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;


-- Source 04_SQL/04_Stored_Procedures/022_customer_eligibility.sql
DELIMITER $$

CREATE PROCEDURE voltgrid.vg_deactivate_customer(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_user INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'CUSTOMER_DEACTIVATE';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_eligibility VARCHAR(24);
    DECLARE v_plan_at DATETIME(6);
    DECLARE v_now DATETIME(6);
    DECLARE v_recorded_at DATETIME(6);
    DECLARE v_id INT UNSIGNED;
    DECLARE v_locked INT UNSIGNED;
    DECLARE v_rank TINYINT;
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE guards CURSOR FOR
      SELECT 2, p.station_id FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
        JOIN voltgrid.charging_ports p USING (port_id)
        WHERE o.user_id = p_user AND r.booking_state = 'confirmed' AND r.booked_from > v_plan_at
      UNION DISTINCT
      SELECT 3, r.port_id FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
        WHERE o.user_id = p_user AND r.booking_state = 'confirmed' AND r.booked_from > v_plan_at
      UNION DISTINCT
      SELECT 4, o.vehicle_id FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
        WHERE o.user_id = p_user AND r.booking_state = 'confirmed' AND r.booked_from > v_plan_at
      ORDER BY 1,2;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_user) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_actor_type <> 'administrator' OR p_user IS NULL OR p_user = 0
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_DEACTIVATION'; END IF;
        SELECT eligibility INTO v_eligibility FROM voltgrid.users WHERE user_id = p_user FOR UPDATE;
        IF v_eligibility IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'USER_NOT_FOUND'; END IF;
        IF v_eligibility <> 'active' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ALREADY_DEACTIVATED'; END IF;
        SET v_plan_at = SYSDATE(6);
        BEGIN
            DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
            OPEN guards;
            scope_loop: LOOP
                FETCH guards INTO v_rank,v_id;
                IF v_done THEN LEAVE scope_loop; END IF;
                IF v_rank = 2 THEN
                    SELECT station_id INTO v_locked FROM voltgrid.stations WHERE station_id = v_id FOR UPDATE;
                ELSEIF v_rank = 3 THEN
                    SELECT port_id INTO v_locked FROM voltgrid.charging_ports WHERE port_id = v_id FOR UPDATE;
                ELSE
                    SELECT vehicle_id INTO v_locked FROM voltgrid.vehicles WHERE vehicle_id = v_id FOR UPDATE;
                END IF;
            END LOOP;
            CLOSE guards;
        END;
        SET v_now = GREATEST(v_plan_at, SYSDATE(6));
        UPDATE voltgrid.users SET eligibility = 'deactivated' WHERE user_id = p_user;
        UPDATE voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
           SET r.booking_state = 'canceled', r.closed_at = v_now, r.close_reason = 'CUSTOMER_DEACTIVATED'
         WHERE o.user_id = p_user AND r.booking_state = 'confirmed' AND r.booked_from > v_now;
        SET v_recorded_at = SYSDATE(6);
        INSERT INTO voltgrid.audit_logs (audit_id,actor_type,actor_ref,actor_label,target_type,target_ref,
                                         action_code,event_at,recorded_at,correlation_key,detail)
        SELECT UUID_SHORT(),p_actor_type,p_actor,p_actor_type,'RESERVATION',CAST(r.reservation_id AS CHAR),
               'ELIGIBILITY_CANCEL',v_now,v_recorded_at,p_key,'CUSTOMER_DEACTIVATED'
          FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
         WHERE o.user_id = p_user AND r.booking_state = 'canceled' AND r.closed_at = v_now
           AND r.close_reason = 'CUSTOMER_DEACTIVATED';
        SET v_ref = p_user;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'CUSTOMER', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;


-- Source 04_SQL/04_Stored_Procedures/030_admission_guards.sql
DELIMITER $$

-- The calling transaction takes the receipt lock before entering this helper.
CREATE PROCEDURE voltgrid.vg_lock_scope(
    IN p_port INT UNSIGNED, IN p_ownership INT UNSIGNED,
    OUT p_customer INT UNSIGNED, OUT p_station INT UNSIGNED,
    OUT p_vehicle INT UNSIGNED, OUT p_connector INT UNSIGNED, OUT p_operator INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    DECLARE v_guard INT UNSIGNED;
    SELECT user_id,vehicle_id INTO p_customer,p_vehicle
      FROM voltgrid.vehicle_ownerships WHERE ownership_id = p_ownership;
    SELECT station_id,connector_type_id INTO p_station,p_connector
      FROM voltgrid.charging_ports WHERE port_id = p_port;
    IF p_customer IS NULL OR p_station IS NULL
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SCOPE_NOT_FOUND'; END IF;

    SELECT user_id INTO v_guard FROM voltgrid.users WHERE user_id = p_customer FOR UPDATE;
    SELECT operator_id INTO p_operator FROM voltgrid.stations WHERE station_id = p_station FOR UPDATE;
    SELECT port_id INTO v_guard FROM voltgrid.charging_ports WHERE port_id = p_port FOR UPDATE;
    SELECT vehicle_id INTO v_guard FROM voltgrid.vehicles WHERE vehicle_id = p_vehicle FOR UPDATE;
    IF NOT EXISTS (SELECT 1 FROM voltgrid.vehicle_ownerships
        WHERE ownership_id = p_ownership AND user_id = p_customer AND vehicle_id = p_vehicle)
       OR NOT EXISTS (SELECT 1 FROM voltgrid.charging_ports
        WHERE port_id = p_port AND station_id = p_station AND connector_type_id = p_connector)
    THEN SIGNAL SQLSTATE '40001' SET MESSAGE_TEXT = 'GUARD_SCOPE_CHANGED'; END IF;
END$$

CREATE PROCEDURE voltgrid.vg_check_admission(
    IN p_port INT UNSIGNED, IN p_station INT UNSIGNED, IN p_vehicle INT UNSIGNED,
    IN p_ownership INT UNSIGNED, IN p_customer INT UNSIGNED, IN p_connector INT UNSIGNED,
    IN p_instant DATETIME(6)
)
SQL SECURITY INVOKER
READS SQL DATA
BEGIN
    IF NOT EXISTS (SELECT 1 FROM voltgrid.users WHERE user_id = p_customer AND eligibility = 'active')
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CUSTOMER_INELIGIBLE'; END IF;
    IF (SELECT COUNT(*) FROM voltgrid.vehicle_ownerships WHERE vehicle_id = p_vehicle
        AND valid_from <= p_instant AND (valid_to IS NULL OR valid_to > p_instant)) <> 1
       OR NOT EXISTS (SELECT 1 FROM voltgrid.vehicle_ownerships WHERE ownership_id = p_ownership
        AND valid_from <= p_instant AND (valid_to IS NULL OR valid_to > p_instant))
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_OWNERSHIP'; END IF;
    IF NOT EXISTS (SELECT 1 FROM voltgrid.vehicles v JOIN voltgrid.vehicle_model_connectors m USING (model_id)
                    WHERE v.vehicle_id = p_vehicle AND m.connector_type_id = p_connector)
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INCOMPATIBLE_CONNECTOR'; END IF;
    IF (SELECT COUNT(*) FROM voltgrid.station_status_history WHERE station_id = p_station
           AND effective_from <= p_instant AND (effective_to IS NULL OR effective_to > p_instant)) <> 1
       OR NOT EXISTS (SELECT 1 FROM voltgrid.station_status_history WHERE station_id = p_station
           AND effective_from <= p_instant AND (effective_to IS NULL OR effective_to > p_instant)
           AND admin_state = 'in_service')
       OR (SELECT COUNT(*) FROM voltgrid.port_status_history WHERE port_id = p_port
           AND effective_from <= p_instant AND (effective_to IS NULL OR effective_to > p_instant)) <> 1
       OR NOT EXISTS (SELECT 1 FROM voltgrid.port_status_history WHERE port_id = p_port
           AND effective_from <= p_instant AND (effective_to IS NULL OR effective_to > p_instant)
           AND admin_state = 'in_service')
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PORT_OUT_OF_SERVICE'; END IF;
    IF EXISTS (SELECT 1 FROM voltgrid.fault_events f JOIN voltgrid.fault_blocks b USING (fault_id)
               WHERE (f.station_id = p_station OR f.port_id = p_port)
                 AND b.block_from <= p_instant AND (b.block_until IS NULL OR b.block_until > p_instant))
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PORT_FAULT_BLOCK'; END IF;
    IF EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks
               WHERE (station_id = p_station OR port_id = p_port) AND task_state = 'in_progress')
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PORT_MAINTENANCE'; END IF;
END$$

CREATE PROCEDURE voltgrid.vg_charging_limit(
    IN p_port INT UNSIGNED, IN p_station INT UNSIGNED, IN p_ownership INT UNSIGNED,
    IN p_vehicle INT UNSIGNED, IN p_reservation BIGINT UNSIGNED,
    IN p_now DATETIME(6), OUT p_ends DATETIME(6)
)
SQL SECURITY INVOKER
READS SQL DATA
BEGIN
    DECLARE v_next DATETIME(6);
    IF p_reservation IS NOT NULL THEN
        SELECT booked_until INTO p_ends FROM voltgrid.reservations
         WHERE reservation_id = p_reservation AND port_id = p_port AND ownership_id = p_ownership
           AND booking_state = 'confirmed' AND booked_from <= p_now
           AND p_now < booked_from + INTERVAL 15 MINUTE AND p_now < booked_until;
        IF p_ends IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RESERVATION_NOT_STARTABLE'; END IF;
    ELSE
        IF EXISTS (SELECT 1 FROM voltgrid.reservations WHERE port_id = p_port AND booking_state = 'confirmed'
                     AND booked_from <= p_now AND p_now < booked_until AND p_now < booked_from + INTERVAL 15 MINUTE)
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RESERVATION_PROTECTED'; END IF;
        SET p_ends = p_now + INTERVAL 60 MINUTE;
        SELECT MIN(booked_from) INTO v_next FROM voltgrid.reservations
         WHERE port_id = p_port AND booking_state = 'confirmed' AND booked_from > p_now;
        IF v_next IS NOT NULL THEN SET p_ends = LEAST(p_ends,v_next - INTERVAL 10 MINUTE); END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
            WHERE o.vehicle_id = p_vehicle AND r.booking_state = 'confirmed'
              AND r.booked_from <= p_now AND p_now < r.booked_until
              AND p_now < r.booked_from + INTERVAL 15 MINUTE)
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'VEHICLE_BOOKING_PROTECTED'; END IF;
        SELECT MIN(r.booked_from) INTO v_next
         FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
         WHERE o.vehicle_id = p_vehicle AND r.booking_state = 'confirmed' AND r.booked_from > p_now;
        IF v_next IS NOT NULL THEN SET p_ends = LEAST(p_ends,v_next); END IF;
    END IF;
    IF EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks WHERE (station_id = p_station OR port_id = p_port)
              AND task_state = 'planned' AND planned_from <= p_now AND planned_until > p_now)
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PORT_MAINTENANCE'; END IF;
    SELECT MIN(planned_from) INTO v_next FROM voltgrid.maintenance_tasks
     WHERE (station_id = p_station OR port_id = p_port) AND task_state = 'planned' AND planned_from > p_now;
    IF v_next IS NOT NULL THEN SET p_ends = LEAST(p_ends,v_next); END IF;
    IF p_ends <= p_now THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'EMPTY_CHARGING_WINDOW'; END IF;
END$$

DELIMITER ;


-- Source 04_SQL/04_Stored_Procedures/031_reservations_and_charging.sql
DELIMITER $$

CREATE PROCEDURE voltgrid.vg_reservation(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_reservation BIGINT UNSIGNED,
    IN p_port INT UNSIGNED, IN p_ownership INT UNSIGNED, IN p_from DATETIME(6), IN p_to DATETIME(6)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'RESERVATION';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_customer INT UNSIGNED;
    DECLARE v_station INT UNSIGNED;
    DECLARE v_vehicle INT UNSIGNED;
    DECLARE v_connector INT UNSIGNED;
    DECLARE v_operator INT UNSIGNED;
    DECLARE v_now DATETIME(6);
    DECLARE v_port INT UNSIGNED;
    DECLARE v_ownership INT UNSIGNED;
    DECLARE v_state VARCHAR(24);
    DECLARE v_from DATETIME(6);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_reservation, p_port, p_ownership, p_from, p_to) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_action IS NULL OR CAST(p_action AS BINARY) NOT IN ('confirm','cancel','expire')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_RESERVATION'; END IF;
        IF p_action = 'confirm' THEN
            IF p_reservation IS NOT NULL OR p_port IS NULL OR p_ownership IS NULL OR p_from IS NULL OR p_to IS NULL
               OR TIMESTAMPDIFF(MICROSECOND,p_from,p_to) NOT BETWEEN 1800000000 AND 7200000000
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_BOOKING_WINDOW'; END IF;
            SET v_port = p_port, v_ownership = p_ownership;
        ELSE
            IF p_reservation IS NULL OR p_port IS NOT NULL OR p_ownership IS NOT NULL OR p_from IS NOT NULL OR p_to IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_RESERVATION'; END IF;
            SELECT port_id,ownership_id INTO v_port,v_ownership FROM voltgrid.reservations WHERE reservation_id = p_reservation;
            IF v_port IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BOOKING_NOT_FOUND'; END IF;
        END IF;
        CALL voltgrid.vg_lock_scope(v_port,v_ownership,v_customer,v_station,v_vehicle,v_connector,v_operator);
        SET v_now = SYSDATE(6);
        IF (p_action = 'expire' AND p_actor_type NOT IN ('administrator','system'))
           OR (p_action <> 'expire' AND (p_actor_type <> 'customer' OR p_actor <> CAST(v_customer AS CHAR)))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RESERVATION_DENIED'; END IF;
        IF p_action = 'confirm' THEN
            CALL voltgrid.vg_check_admission(v_port,v_station,v_vehicle,v_ownership,v_customer,v_connector,v_now);
            IF TIMESTAMPDIFF(MICROSECOND,v_now,p_from) NOT BETWEEN 0 AND 604800000000
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_BOOKING_HORIZON'; END IF;
            IF EXISTS (SELECT 1 FROM voltgrid.reservations r JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
                 WHERE (r.port_id = v_port OR o.vehicle_id = v_vehicle) AND r.booking_state = 'confirmed'
                   AND r.booked_from < p_to AND r.booked_until > p_from AND r.booked_from + INTERVAL 15 MINUTE > v_now)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'BOOKING_CONFLICT'; END IF;
            IF EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks
                 WHERE (station_id = v_station OR port_id = v_port) AND task_state = 'planned'
                   AND planned_from < p_to AND planned_until > p_from)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MAINTENANCE_CONFLICT'; END IF;
            IF EXISTS (SELECT 1 FROM voltgrid.charging_sessions s JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
                 WHERE (s.port_id = v_port OR o.vehicle_id = v_vehicle)
                   AND ((s.session_state = 'charging' AND s.started_at < p_to
                         AND (CASE WHEN s.port_id = v_port AND s.reservation_id IS NULL
                               THEN s.authorized_until + INTERVAL 10 MINUTE ELSE s.authorized_until END) > p_from)
             OR (s.session_state = 'initiated' AND s.initiated_at + INTERVAL 2 MINUTE > v_now
                 AND p_from < CASE WHEN s.port_id = v_port THEN s.initiated_at + INTERVAL 12 MINUTE
                                   ELSE s.initiated_at + INTERVAL 2 MINUTE END)))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHARGING_CLAIM_CONFLICT'; END IF;
            SET v_ref = UUID_SHORT();
            INSERT INTO voltgrid.reservations (reservation_id,port_id,ownership_id,requested_at,booked_from,booked_until,booking_state)
            VALUES (CAST(v_ref AS UNSIGNED),v_port,v_ownership,v_now,p_from,p_to,'confirmed');
        ELSE
            SELECT booking_state,booked_from INTO v_state,v_from FROM voltgrid.reservations
             WHERE reservation_id = p_reservation AND port_id = v_port AND ownership_id = v_ownership FOR UPDATE;
            IF v_state IS NULL OR v_state <> 'confirmed'
               OR (p_action = 'expire' AND v_now < v_from + INTERVAL 15 MINUTE)
               OR (p_action = 'cancel' AND v_now >= v_from + INTERVAL 15 MINUTE)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_BOOKING_TRANSITION'; END IF;
            UPDATE voltgrid.reservations
               SET booking_state = IF(p_action = 'expire','expired','canceled'), closed_at = v_now,
                   close_reason = IF(p_action = 'expire','GRACE_ELAPSED','CUSTOMER_WITHDRAWAL')
             WHERE reservation_id = p_reservation;
            SET v_ref = p_reservation;
        END IF;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'RESERVATION', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

CREATE PROCEDURE voltgrid.vg_charging(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_session BIGINT UNSIGNED, IN p_port INT UNSIGNED,
    IN p_ownership INT UNSIGNED, IN p_reservation BIGINT UNSIGNED,
    IN p_initiation_key VARBINARY(96), IN p_meter VARBINARY(96)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'CHARGING';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_customer INT UNSIGNED;
    DECLARE v_station INT UNSIGNED;
    DECLARE v_vehicle INT UNSIGNED;
    DECLARE v_connector INT UNSIGNED;
    DECLARE v_operator INT UNSIGNED;
    DECLARE v_now DATETIME(6);
    DECLARE v_port INT UNSIGNED;
    DECLARE v_ownership INT UNSIGNED;
    DECLARE v_state VARCHAR(24);
    DECLARE v_initiated DATETIME(6);
    DECLARE v_ends DATETIME(6);
    DECLARE v_family INT UNSIGNED;
    DECLARE v_tariff INT UNSIGNED;
    DECLARE v_reserved BIGINT UNSIGNED;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_session, p_port, p_ownership, p_reservation, HEX(p_initiation_key), HEX(p_meter)) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_action IS NULL OR CAST(p_action AS BINARY) NOT IN ('initiate','start','fail','timeout','complete','interrupt')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CHARGING_ACTION'; END IF;
        IF p_action = 'initiate' THEN
            IF p_session IS NOT NULL OR p_port IS NULL OR p_ownership IS NULL OR p_initiation_key IS NOT NULL OR p_meter IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_INITIATION'; END IF;
            SET v_port = p_port, v_ownership = p_ownership;
        ELSE
            IF p_session IS NULL OR p_port IS NOT NULL OR p_ownership IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CHARGING_ACTION'; END IF;
            SELECT port_id,ownership_id INTO v_port,v_ownership FROM voltgrid.charging_sessions WHERE session_id = p_session;
            IF v_port IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_FOUND'; END IF;
        END IF;
        CALL voltgrid.vg_lock_scope(v_port,v_ownership,v_customer,v_station,v_vehicle,v_connector,v_operator);
        IF (p_actor_type = 'customer' AND (p_actor <> CAST(v_customer AS CHAR) OR p_action NOT IN ('initiate','complete')))
           OR p_actor_type NOT IN ('customer','administrator','system')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_DENIED'; END IF;

        IF p_action = 'start' THEN
            IF p_initiation_key IS NULL OR OCTET_LENGTH(p_initiation_key) = 0 OR p_meter IS NULL OR OCTET_LENGTH(p_meter) = 0
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_START'; END IF;
            IF NOT EXISTS (SELECT 1 FROM voltgrid.operation_requests WHERE operation_code = 'CHARGING'
                AND request_key = p_initiation_key AND result_code = 'OK'
                AND result_ref = CONCAT(p_session,'/',COALESCE(p_reservation,0)))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INITIATION_MISMATCH'; END IF;
            SELECT tariff_id INTO v_family FROM voltgrid.tariffs
             WHERE operator_id = v_operator AND connector_type_id = v_connector FOR UPDATE;
            IF v_family IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARIFF_UNAVAILABLE'; END IF;
        END IF;
        SET v_now = SYSDATE(6);
        IF p_action IN ('initiate','start') THEN
            CALL voltgrid.vg_check_admission(v_port,v_station,v_vehicle,v_ownership,v_customer,v_connector,v_now);
            CALL voltgrid.vg_charging_limit(v_port,v_station,v_ownership,v_vehicle,p_reservation,v_now,v_ends);
            IF EXISTS (SELECT 1 FROM voltgrid.charging_sessions s JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
                WHERE (s.port_id = v_port OR o.vehicle_id = v_vehicle)
                  AND (p_session IS NULL OR s.session_id <> p_session) AND s.session_state IN ('initiated','charging'))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_CLAIMED'; END IF;
        END IF;

        IF p_action = 'initiate' THEN
            SET v_ref = UUID_SHORT();
            INSERT INTO voltgrid.charging_sessions (session_id,port_id,ownership_id,session_state,initiated_at)
            VALUES (CAST(v_ref AS UNSIGNED),v_port,v_ownership,'initiated',v_now);
            SET v_ref = CONCAT(v_ref,'/',COALESCE(p_reservation,0));
        ELSEIF p_action = 'start' THEN
            IF p_reservation IS NOT NULL THEN
                SELECT reservation_id INTO v_reserved FROM voltgrid.reservations
                 WHERE reservation_id = p_reservation AND booking_state = 'confirmed' FOR UPDATE;
                IF v_reserved IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RESERVATION_NOT_STARTABLE'; END IF;
            END IF;
            SELECT session_state,initiated_at INTO v_state,v_initiated FROM voltgrid.charging_sessions
             WHERE session_id = p_session AND port_id = v_port AND ownership_id = v_ownership FOR UPDATE;
            IF v_state IS NULL OR v_state <> 'initiated' OR v_now >= v_initiated + INTERVAL 2 MINUTE
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'STARTUP_NOT_AVAILABLE'; END IF;
            IF (SELECT COUNT(*) FROM voltgrid.tariff_versions WHERE tariff_id = v_family AND effective_from <= v_now
                AND (effective_to IS NULL OR effective_to > v_now) AND published_at <= v_now) <> 1
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARIFF_UNAVAILABLE'; END IF;
            SELECT tariff_version_id INTO v_tariff FROM voltgrid.tariff_versions WHERE tariff_id = v_family
              AND effective_from <= v_now AND (effective_to IS NULL OR effective_to > v_now) AND published_at <= v_now;
            IF v_reserved IS NOT NULL THEN
                UPDATE voltgrid.reservations SET booking_state = 'fulfilled', closed_at = v_now, close_reason = 'ACTUAL_START'
                 WHERE reservation_id = v_reserved;
            END IF;
            UPDATE voltgrid.charging_sessions SET session_state = 'charging', started_at = v_now,
                   authorized_until = v_ends, tariff_version_id = v_tariff, reservation_id = v_reserved, meter_identity = p_meter
             WHERE session_id = p_session;
            SET v_ref = p_session;
        ELSE
            IF p_reservation IS NOT NULL OR p_meter IS NOT NULL OR p_initiation_key IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CHARGING_ACTION'; END IF;
            SELECT session_state,initiated_at,authorized_until INTO v_state,v_initiated,v_ends
              FROM voltgrid.charging_sessions WHERE session_id = p_session FOR UPDATE;
            IF p_action IN ('fail','timeout') THEN
                IF v_state <> 'initiated' OR (p_action = 'timeout' AND v_now < v_initiated + INTERVAL 2 MINUTE)
                THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_STARTUP_OUTCOME'; END IF;
                UPDATE voltgrid.charging_sessions SET session_state = 'failed', terminal_at = v_now,
                       end_reason = IF(p_action = 'timeout','STARTUP_TIMEOUT','STARTUP_FAILURE') WHERE session_id = p_session;
            ELSE
                IF v_state <> 'charging' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_STOP'; END IF;
                UPDATE voltgrid.charging_sessions SET
                   session_state = IF(p_action = 'interrupt' AND v_now < v_ends,'interrupted','completed'),
                   terminal_at = LEAST(v_now,v_ends),
                   end_reason = CASE WHEN v_now >= v_ends THEN 'AUTHORIZED_END'
                                     WHEN p_action = 'interrupt' THEN 'MANUAL_INTERRUPTION' ELSE 'COMPLETED' END
                 WHERE session_id = p_session;
            END IF;
            SET v_ref = p_session;
        END IF;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'SESSION', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;


-- Source 04_SQL/04_Stored_Procedures/040_meter_ingest_and_review.sql
DELIMITER $$

CREATE PROCEDURE voltgrid.vg_meter_flag(
    IN p_session BIGINT UNSIGNED, IN p_reading INT UNSIGNED,
    IN p_kind VARCHAR(24), IN p_expected DATETIME(6), IN p_material BOOLEAN,
    IN p_detail VARCHAR(256)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    DECLARE v_number INT UNSIGNED;
    IF @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM voltgrid.metering_anomalies
        WHERE session_id = p_session AND reading_no <=> p_reading AND kind = p_kind
          AND expected_at <=> p_expected AND disposition = 'open') THEN
        SELECT COALESCE(MAX(anomaly_no),0)+1 INTO v_number FROM voltgrid.metering_anomalies
         WHERE session_id = p_session;
        INSERT INTO voltgrid.metering_anomalies
           (session_id,anomaly_no,reading_no,kind,material,expected_at,detected_at,evidence)
        VALUES (p_session,v_number,p_reading,p_kind,p_material,p_expected,SYSDATE(6),p_detail);
    END IF;
END$$

CREATE PROCEDURE voltgrid.vg_meter(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_session BIGINT UNSIGNED, IN p_segment SMALLINT UNSIGNED,
    IN p_event VARBINARY(96), IN p_meter VARBINARY(96), IN p_observed DATETIME(6),
    IN p_register VARCHAR(32) CHARACTER SET ascii, IN p_evidence VARBINARY(96),
    IN p_anomaly INT UNSIGNED, IN p_disposition VARCHAR(24)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'METER';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_state VARCHAR(24);
    DECLARE v_bound VARBINARY(96);
    DECLARE v_start DATETIME(6);
    DECLARE v_end DATETIME(6);
    DECLARE v_now DATETIME(6);
    DECLARE v_segment SMALLINT UNSIGNED;
    DECLARE v_last_epoch DATETIME(6);
    DECLARE v_read INT UNSIGNED;
    DECLARE v_existing_segment SMALLINT UNSIGNED;
    DECLARE v_existing_at DATETIME(6);
    DECLARE v_existing_meter VARBINARY(96);
    DECLARE v_existing_register DECIMAL(16,3);
    DECLARE v_value DECIMAL(16,3);
    DECLARE v_rated DECIMAL(8,3);
    DECLARE v_conflict BOOLEAN DEFAULT FALSE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_session, p_segment, HEX(p_event), HEX(p_meter), p_observed, p_register, HEX(p_evidence), p_anomaly, p_disposition) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_actor_type NOT IN ('administrator','system') OR p_session IS NULL OR p_action IS NULL
           OR CAST(p_action AS BINARY) NOT IN ('segment','reading','review')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_METER_ACTION'; END IF;
        SELECT s.session_state,s.meter_identity,s.started_at,COALESCE(s.terminal_at,s.authorized_until)
          INTO v_state,v_bound,v_start,v_end FROM voltgrid.charging_sessions s
         WHERE s.session_id = p_session FOR UPDATE;
        IF v_state IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_FOUND'; END IF;
        IF v_state NOT IN ('charging','completed','interrupted')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOT_A_METERED_SESSION'; END IF;
        SET v_now = SYSDATE(6);
        IF p_action = 'segment' THEN
            IF p_observed IS NULL OR p_observed < v_start OR p_observed > LEAST(v_now,v_end)
               OR p_event IS NOT NULL OR p_meter IS NOT NULL OR p_register IS NOT NULL OR p_segment IS NOT NULL
               OR p_anomaly IS NOT NULL OR p_disposition IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_METER_SEGMENT'; END IF;
            SELECT COALESCE(MAX(segment_no),0)+1,MAX(effective_from) INTO v_segment,v_last_epoch
              FROM voltgrid.meter_segments WHERE session_id = p_session;
            IF (v_segment = 1 AND p_observed <> v_start)
               OR (v_segment > 1 AND (p_evidence IS NULL OR LENGTH(p_evidence) = 0 OR p_observed <= v_last_epoch))
               OR EXISTS (SELECT 1 FROM voltgrid.session_energy_records
                          WHERE session_id = p_session AND segment_no IS NOT NULL AND observed_at > p_observed)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_METER_SEGMENT'; END IF;
            INSERT INTO voltgrid.meter_segments (session_id,segment_no,effective_from,evidence_ref)
            VALUES (p_session,v_segment,p_observed,p_evidence);
            IF v_segment > 1 THEN
                CALL voltgrid.vg_meter_flag(p_session,NULL,'reset',p_observed,1,'Explicit reset evidence registered');
            END IF;
            SET v_ref = CONCAT(p_session,'/',v_segment);
        ELSEIF p_action = 'reading' THEN
            IF p_event IS NULL OR LENGTH(p_event) = 0 OR p_meter IS NULL OR LENGTH(p_meter) = 0
               OR p_observed IS NULL OR p_observed > v_now + INTERVAL 60 SECOND
               OR p_register IS NULL OR NOT REGEXP_LIKE(p_register,'^[0-9]{1,13}([.][0-9]{1,3})?$','c')
               OR REGEXP_LIKE(p_register,'[^0-9.]','c') OR p_evidence IS NOT NULL OR p_anomaly IS NOT NULL OR p_disposition IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_READING'; END IF;
            SET v_value = CAST(p_register AS DECIMAL(16,3)), v_segment = p_segment;
            IF NOT (p_meter <=> v_bound) THEN SET v_segment = NULL; END IF;
            IF v_segment IS NOT NULL AND NOT EXISTS (SELECT 1 FROM voltgrid.meter_segments m
               WHERE m.session_id = p_session AND m.segment_no = v_segment
                 AND p_observed >= m.effective_from - INTERVAL 60 SECOND
                 AND NOT EXISTS (SELECT 1 FROM voltgrid.meter_segments n WHERE n.session_id = m.session_id
                     AND n.segment_no = m.segment_no + 1 AND n.effective_from < p_observed))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_READING_SEGMENT'; END IF;
            SELECT reading_no,segment_no,observed_at,observed_meter,cumulative_kwh
              INTO v_read,v_existing_segment,v_existing_at,v_existing_meter,v_existing_register
              FROM voltgrid.session_energy_records WHERE session_id = p_session AND event_token = p_event;
            IF v_read IS NOT NULL THEN
                IF NOT (v_existing_segment <=> v_segment AND v_existing_at <=> p_observed
                        AND v_existing_meter <=> p_meter AND v_existing_register <=> v_value) THEN
                    CALL voltgrid.vg_meter_flag(p_session,v_read,'duplicate_conflict',p_observed,1,
                                                'Same event token carried a changed observation');
                    SET v_code = 'READING_CONFLICT';
                ELSE
                    SET v_code = 'READING_REPLAY';
                END IF;
            ELSE
                SELECT COALESCE(MAX(reading_no),0)+1 INTO v_read
                  FROM voltgrid.session_energy_records WHERE session_id = p_session;
                INSERT INTO voltgrid.session_energy_records
                   (session_id,reading_no,event_token,segment_no,observed_meter,observed_at,received_at,cumulative_kwh)
                VALUES (p_session,v_read,p_event,v_segment,p_meter,p_observed,v_now,v_value);
                IF NOT (p_meter <=> v_bound) THEN
                    CALL voltgrid.vg_meter_flag(p_session,v_read,'meter_mismatch',p_observed,1,'Unexpected stable meter');
                ELSEIF v_segment IS NULL OR p_observed < v_start - INTERVAL 60 SECOND OR p_observed > v_end + INTERVAL 60 SECOND THEN
                    CALL voltgrid.vg_meter_flag(p_session,v_read,'historical_conflict',p_observed,1,'Observation outside supported evidence window or epoch');
                END IF;
                IF (v_state <> 'charging' AND v_now >= v_end + INTERVAL 24 HOUR)
                   OR EXISTS (SELECT 1 FROM voltgrid.session_charges WHERE session_id = p_session) THEN
                    CALL voltgrid.vg_meter_flag(p_session,v_read,'late_reading',p_observed,1,'Observation arrived after settlement cutoff or issuance');
                END IF;
                IF v_segment IS NOT NULL THEN
                    SELECT p.rated_kw INTO v_rated FROM voltgrid.charging_sessions s
                      JOIN voltgrid.charging_ports p USING (port_id) WHERE s.session_id = p_session;
                    SELECT EXISTS (SELECT 1 FROM (
                        SELECT observed_at AS t,cumulative_kwh AS k,
                               LAG(observed_at) OVER ordered AS prev_t,LAG(cumulative_kwh) OVER ordered AS prev_k,
                               reading_no AS id,LAG(reading_no) OVER ordered AS prev_id
                          FROM voltgrid.session_energy_records
                         WHERE session_id = p_session AND segment_no = v_segment AND observed_meter = v_bound
                        WINDOW ordered AS (ORDER BY observed_at,event_token)
                    ) d WHERE (id = v_read OR prev_id = v_read) AND prev_t IS NOT NULL AND (t <= prev_t OR k < prev_k))
                    INTO v_conflict;
                    IF v_conflict THEN
                        CALL voltgrid.vg_meter_flag(p_session,v_read,'negative_delta',p_observed,1,'Nonpositive interval or decreasing within-epoch register');
                    END IF;
                    SELECT EXISTS (SELECT 1 FROM (
                        SELECT observed_at AS t,cumulative_kwh AS k,
                               LAG(observed_at) OVER ordered AS prev_t,LAG(cumulative_kwh) OVER ordered AS prev_k,
                               reading_no AS id,LAG(reading_no) OVER ordered AS prev_id
                          FROM voltgrid.session_energy_records
                         WHERE session_id = p_session AND segment_no = v_segment AND observed_meter = v_bound
                        WINDOW ordered AS (ORDER BY observed_at,event_token)
                    ) d WHERE (id = v_read OR prev_id = v_read) AND t > prev_t AND k >= prev_k
                         AND (k - prev_k - 0.002) * 3600000000 > 1.05 * v_rated * TIMESTAMPDIFF(MICROSECOND,prev_t,t))
                    INTO v_conflict;
                    IF v_conflict THEN
                        CALL voltgrid.vg_meter_flag(p_session,v_read,'power_limit',p_observed,1,'Delta exceeds simulation review envelope');
                    END IF;
                END IF;
            END IF;
            SET v_ref = CONCAT(p_session,'/',v_read);
        ELSE
            IF p_actor_type <> 'administrator' OR p_anomaly IS NULL OR p_disposition IS NULL
               OR CAST(p_disposition AS BINARY) NOT IN ('accepted_evidence','rejected_evidence','reconciled')
               OR p_evidence IS NULL OR LENGTH(p_evidence) = 0 OR p_segment IS NOT NULL OR p_event IS NOT NULL
               OR p_meter IS NOT NULL OR p_observed IS NOT NULL OR p_register IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_METER_REVIEW'; END IF;
            UPDATE voltgrid.metering_anomalies SET disposition = p_disposition
             WHERE session_id = p_session AND anomaly_no = p_anomaly AND disposition = 'open';
            IF ROW_COUNT() <> 1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ANOMALY_NOT_OPEN'; END IF;
            CALL voltgrid.vg_audit(p_actor_type,p_actor,'METER_ANOMALY',CONCAT(p_session,'/',p_anomaly),
                                  'METER_DISPOSITION',p_key,CONCAT(UPPER(p_disposition),' REF:',HEX(p_evidence)),v_now);
            SET v_ref = CONCAT(p_session,'/',p_anomaly);
        END IF;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'METER_EVIDENCE', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;


-- Source 04_SQL/04_Stored_Procedures/041_assessment_and_issuance.sql
DELIMITER $$

-- Select eligible evidence for one slot without reusing a reading.
CREATE PROCEDURE voltgrid.vg_pick_reading(
    IN p_session BIGINT UNSIGNED, IN p_meter VARBINARY(96), IN p_at DATETIME(6),
    IN p_cutoff DATETIME(6), IN p_selection JSON, OUT p_reading INT UNSIGNED
)
SQL SECURITY INVOKER
READS SQL DATA
BEGIN
    SET p_reading = NULL;
    SELECT r.reading_no INTO p_reading FROM voltgrid.session_energy_records r
     WHERE r.session_id = p_session AND r.segment_no IS NOT NULL AND r.observed_meter = p_meter
       AND r.observed_at BETWEEN p_at - INTERVAL 60 SECOND AND p_at + INTERVAL 60 SECOND
       AND r.received_at <= p_cutoff
       AND NOT EXISTS (SELECT 1 FROM JSON_TABLE(p_selection,'$[*]' COLUMNS (id INT PATH '$.id')) s
                       WHERE s.id = r.reading_no)
       AND NOT EXISTS (SELECT 1 FROM voltgrid.metering_anomalies a
                       WHERE a.session_id = r.session_id AND a.reading_no = r.reading_no AND a.disposition = 'rejected_evidence')
     ORDER BY ABS(TIMESTAMPDIFF(MICROSECOND,p_at,r.observed_at)),r.observed_at,r.event_token
     LIMIT 1;
END$$

CREATE PROCEDURE voltgrid.vg_assess_energy(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_session BIGINT UNSIGNED, IN p_mode VARCHAR(16)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'ENERGY_ASSESS';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_state VARCHAR(24);
    DECLARE v_meter VARBINARY(96);
    DECLARE v_port INT UNSIGNED;
    DECLARE v_start DATETIME(6);
    DECLARE v_end DATETIME(6);
    DECLARE v_now DATETIME(6);
    DECLARE v_slot DATETIME(6);
    DECLARE v_read INT UNSIGNED;
    DECLARE v_selection JSON;
    DECLARE v_revision INT UNSIGNED;
    DECLARE v_rating DECIMAL(8,3);
    DECLARE v_energy DECIMAL(18,3);
    DECLARE v_bad BOOLEAN;
    DECLARE v_review BOOLEAN DEFAULT FALSE;
    DECLARE v_issued BOOLEAN;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_session, p_mode) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_mode IS NULL OR CAST(p_mode AS BINARY) NOT IN ('auto','manual') OR p_session IS NULL
           OR (p_mode = 'manual' AND p_actor_type <> 'administrator')
           OR (p_mode = 'auto' AND p_actor_type <> 'system')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_ASSESSMENT'; END IF;
        SELECT session_state,meter_identity,port_id,started_at,terminal_at
          INTO v_state,v_meter,v_port,v_start,v_end FROM voltgrid.charging_sessions
         WHERE session_id = p_session FOR UPDATE;
        IF v_state IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_FOUND'; END IF;
        IF v_state NOT IN ('completed','interrupted') OR v_end <= v_start
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_ASSESSABLE'; END IF;
        SET v_now = SYSDATE(6), v_selection = JSON_ARRAY();
        IF v_end > v_now THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_ASSESSABLE'; END IF;
        SELECT EXISTS(SELECT 1 FROM voltgrid.session_charges WHERE session_id = p_session) INTO v_issued;
        IF p_mode = 'auto' AND (v_now >= v_end + INTERVAL 24 HOUR OR v_issued)
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MANUAL_REVIEW_REQUIRED'; END IF;

        CALL voltgrid.vg_pick_reading(p_session,v_meter,v_start,v_now,v_selection,v_read);
        IF v_read IS NULL THEN
            CALL voltgrid.vg_meter_flag(p_session,NULL,'missing_start',v_start,1,'Missing separately identifiable start evidence');
            SET v_review = TRUE;
        ELSE
            SET v_selection = JSON_ARRAY_APPEND(v_selection,'$',JSON_OBJECT('id',v_read,'role','start'));
        END IF;
        CALL voltgrid.vg_pick_reading(p_session,v_meter,v_end,v_now,v_selection,v_read);
        IF v_read IS NULL THEN
            CALL voltgrid.vg_meter_flag(p_session,NULL,'missing_end',v_end,1,'Missing separately identifiable end evidence');
            SET v_review = TRUE;
        ELSE
            SET v_selection = JSON_ARRAY_APPEND(v_selection,'$',JSON_OBJECT('id',v_read,'role','end'));
        END IF;
        SET v_slot = v_start + INTERVAL 15 MINUTE;
        WHILE v_slot < v_end DO
            CALL voltgrid.vg_pick_reading(p_session,v_meter,v_slot,v_now,v_selection,v_read);
            IF v_read IS NULL THEN
                IF p_mode = 'auto' OR NOT EXISTS (SELECT 1 FROM voltgrid.metering_anomalies
                    WHERE session_id = p_session AND kind = 'missing_interior' AND expected_at = v_slot AND disposition = 'reconciled') THEN
                    CALL voltgrid.vg_meter_flag(p_session,NULL,'missing_interior',v_slot,1,'Missing cadence slot');
                    SET v_review = TRUE;
                END IF;
            ELSE
                SET v_selection = JSON_ARRAY_APPEND(v_selection,'$',JSON_OBJECT('id',v_read,'role','interior'));
            END IF;
            SET v_slot = v_slot + INTERVAL 15 MINUTE;
        END WHILE;
        SELECT rated_kw INTO v_rating FROM voltgrid.charging_ports WHERE port_id = v_port;
        SELECT COALESCE(SUM(IF(segment_no = prev_seg,k - prev_k,0)),0),
               COALESCE(MAX(CASE WHEN prev_t IS NULL THEN slot_role <> 'start'
                                  WHEN prev_t > t THEN 1
                                  WHEN segment_no = prev_seg THEN (prev_t = t OR k < prev_k OR
                                   ((k - prev_k - 0.002) * 3600000000 >
                                     1.05 * v_rating * TIMESTAMPDIFF(MICROSECOND,prev_t,t) AND p_mode = 'auto'))
                                  ELSE (segment_no <> prev_seg + 1 OR
                                      ABS(TIMESTAMPDIFF(MICROSECOND,prev_t,epoch_start)) > 60000000 OR
                                      ABS(TIMESTAMPDIFF(MICROSECOND,t,epoch_start)) > 60000000) END),0)
          INTO v_energy,v_bad FROM (
             SELECT r.observed_at AS t,r.cumulative_kwh AS k,r.segment_no,m.effective_from AS epoch_start,
                    j.slot_role,LAG(r.segment_no) OVER w AS prev_seg,LAG(r.observed_at) OVER w AS prev_t,
                    LAG(r.cumulative_kwh) OVER w AS prev_k
               FROM JSON_TABLE(v_selection,'$[*]' COLUMNS(id INT PATH '$.id',slot_role VARCHAR(24) PATH '$.role')) j
               JOIN voltgrid.session_energy_records r ON r.session_id = p_session AND r.reading_no = j.id
               JOIN voltgrid.meter_segments m USING (session_id,segment_no)
             WINDOW w AS (ORDER BY r.observed_at,r.segment_no,r.event_token)
          ) selected_rows;
        IF v_bad OR v_energy < 0 OR v_energy > 999999999.999
           OR EXISTS (SELECT 1 FROM JSON_TABLE(v_selection,'$[*]' COLUMNS (id INT PATH '$.id',slot_role VARCHAR(24) PATH '$.role')) j
               JOIN voltgrid.session_energy_records r ON r.session_id = p_session AND r.reading_no = j.id
               WHERE j.slot_role = 'end' AND EXISTS (SELECT 1 FROM JSON_TABLE(v_selection,'$[*]' COLUMNS (id INT PATH '$.id')) k
                  JOIN voltgrid.session_energy_records x ON x.session_id = p_session AND x.reading_no = k.id
                  WHERE x.observed_at > r.observed_at))
        THEN
            CALL voltgrid.vg_meter_flag(p_session,NULL,'historical_conflict',v_end,1,'Selected evidence has an invalid time, epoch, or delta');
            SET v_review = TRUE;
        END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.metering_anomalies WHERE session_id = p_session AND material = 1 AND disposition = 'open')
        THEN SET v_review = TRUE; END IF;
        SELECT COALESCE(MAX(revision),0)+1 INTO v_revision FROM voltgrid.session_energy_assessments WHERE session_id = p_session;
        IF NOT v_review AND NOT v_issued THEN
            UPDATE voltgrid.session_energy_assessments SET validation_state = 'superseded'
             WHERE session_id = p_session AND validation_state = 'accepted';
        END IF;
        INSERT INTO voltgrid.session_energy_assessments
           (session_id,revision,validation_state,evidence_cutoff,accepted_kwh,reviewed_at,reviewer_ref,method_code)
        VALUES (p_session,v_revision,IF(v_review,'under_review','accepted'),v_now,IF(v_review,NULL,v_energy),v_now,p_actor,
                IF(p_mode = 'manual','MANUAL_EVIDENCE','AUTO_EVIDENCE'));
        INSERT INTO voltgrid.assessment_readings (session_id,revision,reading_no,role)
        SELECT p_session,v_revision,id,slot_role FROM JSON_TABLE(v_selection,'$[*]'
            COLUMNS(id INT PATH '$.id',slot_role VARCHAR(24) PATH '$.role')) j;
        INSERT INTO voltgrid.assessment_anomalies (session_id,revision,anomaly_no,disposition_snapshot,material_snapshot)
        SELECT p_session,v_revision,anomaly_no,disposition,material FROM voltgrid.metering_anomalies WHERE session_id = p_session;
        IF v_review THEN SET v_code = 'ASSESSMENT_REVIEW_REQUIRED'; END IF;
        SET v_ref = CONCAT(p_session,'/',v_revision);
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'ASSESSMENT', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

CREATE PROCEDURE voltgrid.vg_issue_charge(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_session BIGINT UNSIGNED, IN p_revision INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'CHARGE_ISSUE';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_state VARCHAR(24);
    DECLARE v_tariff INT UNSIGNED;
    DECLARE v_end DATETIME(6);
    DECLARE v_now DATETIME(6);
    DECLARE v_assessed DATETIME(6);
    DECLARE v_method VARCHAR(32);
    DECLARE v_energy DECIMAL(12,3);
    DECLARE v_rate DECIMAL(10,4);
    DECLARE v_amount DECIMAL(22,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_session, p_revision) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_session IS NULL OR p_revision IS NULL OR p_actor_type NOT IN ('administrator','system')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_ISSUANCE'; END IF;
        SELECT session_state,tariff_version_id,terminal_at INTO v_state,v_tariff,v_end
          FROM voltgrid.charging_sessions WHERE session_id = p_session FOR UPDATE;
        IF v_state IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_FOUND'; END IF;
        IF v_state NOT IN ('completed','interrupted') OR v_tariff IS NULL
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SESSION_NOT_BILLABLE'; END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.session_charges WHERE session_id = p_session)
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHARGE_ALREADY_ISSUED'; END IF;
        SELECT evidence_cutoff,method_code,accepted_kwh INTO v_assessed,v_method,v_energy
          FROM voltgrid.session_energy_assessments
         WHERE session_id = p_session AND revision = p_revision AND validation_state = 'accepted' FOR UPDATE;
        IF v_assessed IS NULL OR v_assessed < v_end OR v_energy IS NULL
           OR v_method NOT IN ('AUTO_EVIDENCE','MANUAL_EVIDENCE')
           OR (SELECT COUNT(*) FROM voltgrid.session_energy_assessments WHERE session_id = p_session AND validation_state = 'accepted') <> 1
           OR NOT EXISTS (SELECT 1 FROM voltgrid.assessment_readings WHERE session_id = p_session AND revision = p_revision AND role = 'start')
           OR NOT EXISTS (SELECT 1 FROM voltgrid.assessment_readings WHERE session_id = p_session AND revision = p_revision AND role = 'end')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ASSESSMENT_NOT_ELIGIBLE'; END IF;
        SET v_now = SYSDATE(6);
        IF v_now >= v_end + INTERVAL 24 HOUR AND (v_method <> 'MANUAL_EVIDENCE' OR p_actor_type <> 'administrator')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MANUAL_ISSUANCE_REQUIRED'; END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.metering_anomalies WHERE session_id = p_session AND material = 1 AND disposition = 'open')
           OR EXISTS (SELECT 1 FROM voltgrid.session_energy_records WHERE session_id = p_session AND received_at > v_assessed)
           OR EXISTS (SELECT 1 FROM voltgrid.session_energy_assessments WHERE session_id = p_session AND revision > p_revision AND validation_state = 'under_review')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ASSESSMENT_STALE'; END IF;
        SELECT rate_cny_per_kwh INTO v_rate FROM voltgrid.tariff_versions WHERE tariff_version_id = v_tariff;
        SET v_amount = ROUND(v_energy * v_rate,2);
        IF v_amount > 999999999999.99 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHARGE_OUT_OF_RANGE'; END IF;
        INSERT INTO voltgrid.session_charges
           (session_id,assessment_revision,billed_kwh,applied_rate,rounding_code,amount_cny,issued_at)
        VALUES (p_session,p_revision,v_energy,v_rate,'HALF_UP_2',v_amount,v_now);
        SET v_ref = p_session;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'CHARGE', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;


-- Source 04_SQL/04_Stored_Procedures/050_payments_and_refunds.sql
DELIMITER $$

CREATE PROCEDURE voltgrid.vg_payment(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_charge BIGINT UNSIGNED,
    IN p_payment BIGINT UNSIGNED, IN p_method INT UNSIGNED,
    IN p_amount VARCHAR(32) CHARACTER SET ascii, IN p_outcome VARCHAR(24)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'PAYMENT';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_charge DECIMAL(14,2);
    DECLARE v_amount DECIMAL(14,2);
    DECLARE v_state VARCHAR(24);
    DECLARE v_requested DATETIME(6);
    DECLARE v_now DATETIME(6);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_charge, p_payment, p_method, p_amount, p_outcome) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_actor_type NOT IN ('administrator','system') OR p_charge IS NULL
           OR p_action IS NULL OR CAST(p_action AS BINARY) NOT IN ('request','reconcile','resolve')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_PAYMENT'; END IF;
        SELECT amount_cny INTO v_charge FROM voltgrid.session_charges WHERE session_id = p_charge FOR UPDATE;
        IF v_charge IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHARGE_NOT_FOUND'; END IF;
        IF v_charge = 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ZERO_CHARGE'; END IF;
        SET v_now = SYSDATE(6);
        IF p_action = 'request' THEN
            IF p_payment IS NOT NULL OR p_method IS NULL OR p_outcome IS NOT NULL OR p_amount IS NULL
               OR NOT REGEXP_LIKE(p_amount,'^[0-9]{1,12}([.][0-9]{1,2})?$','c')
               OR REGEXP_LIKE(p_amount,'[^0-9.]','c')
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_PAYMENT'; END IF;
            IF CAST(p_amount AS DECIMAL(14,2)) <> v_charge
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AMOUNT_MISMATCH'; END IF;
            IF NOT EXISTS (SELECT 1 FROM voltgrid.payment_methods WHERE method_id = p_method AND enabled = 1)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'METHOD_UNAVAILABLE'; END IF;
            IF EXISTS (SELECT 1 FROM voltgrid.payments
                       WHERE charge_session_id = p_charge AND payment_state IN ('pending','reconciliation_required','succeeded'))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CAPTURE_ALREADY_CLAIMED'; END IF;
            SET v_ref = UUID_SHORT();
            INSERT INTO voltgrid.payments
               (payment_id,charge_session_id,method_id,attempt_key,requested_amount,payment_state,requested_at)
            VALUES (CAST(v_ref AS UNSIGNED),p_charge,p_method,p_key,v_charge,'pending',v_now);
        ELSE
            IF p_payment IS NULL OR p_method IS NOT NULL OR p_amount IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_PAYMENT'; END IF;
            SELECT payment_state,requested_at,requested_amount INTO v_state,v_requested,v_amount
              FROM voltgrid.payments WHERE payment_id = p_payment AND charge_session_id = p_charge FOR UPDATE;
            IF v_state IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PAYMENT_NOT_FOUND'; END IF;
            IF v_amount <> v_charge THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'AMOUNT_MISMATCH'; END IF;
            IF p_action = 'reconcile' THEN
                IF p_outcome IS NOT NULL OR v_state <> 'pending' OR v_now < v_requested + INTERVAL 30 MINUTE
                THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_RECONCILIATION'; END IF;
                UPDATE voltgrid.payments SET payment_state = 'reconciliation_required', outcome_code = 'UNCERTAIN'
                 WHERE payment_id = p_payment;
            ELSE
                IF p_outcome IS NULL OR CAST(p_outcome AS BINARY) NOT IN ('succeeded','failed','canceled')
                   OR v_state NOT IN ('pending','reconciliation_required')
                THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_PAYMENT_OUTCOME'; END IF;
                IF (v_state = 'reconciliation_required' OR v_now >= v_requested + INTERVAL 30 MINUTE)
                   AND p_actor_type <> 'administrator'
                THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RECONCILIATION_REQUIRED'; END IF;
                UPDATE voltgrid.payments
                   SET payment_state = p_outcome, resolved_at = v_now, outcome_code = CONCAT('CONFIRMED_',UPPER(p_outcome))
                 WHERE payment_id = p_payment;
            END IF;
            SET v_ref = p_payment;
        END IF;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'PAYMENT', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

CREATE PROCEDURE voltgrid.vg_refund(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_payment BIGINT UNSIGNED, IN p_refund BIGINT UNSIGNED,
    IN p_amount VARCHAR(32) CHARACTER SET ascii, IN p_reason VARCHAR(32) CHARACTER SET ascii,
    IN p_outcome VARCHAR(24)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'REFUND';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_charge BIGINT UNSIGNED;
    DECLARE v_locked_charge BIGINT UNSIGNED;
    DECLARE v_captured DECIMAL(14,2);
    DECLARE v_used DECIMAL(24,2);
    DECLARE v_amount DECIMAL(14,2);
    DECLARE v_state VARCHAR(24);
    DECLARE v_now DATETIME(6);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_payment, p_refund, p_amount, p_reason, p_outcome) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_actor_type NOT IN ('administrator','system') OR p_payment IS NULL
           OR p_action IS NULL OR CAST(p_action AS BINARY) NOT IN ('request','resolve')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_REFUND'; END IF;
        SELECT charge_session_id INTO v_charge FROM voltgrid.payments WHERE payment_id = p_payment;
        IF v_charge IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PAYMENT_NOT_FOUND'; END IF;
        SELECT session_id INTO v_locked_charge FROM voltgrid.session_charges WHERE session_id = v_charge FOR UPDATE;
        SELECT requested_amount INTO v_captured FROM voltgrid.payments
         WHERE payment_id = p_payment AND charge_session_id = v_locked_charge AND payment_state = 'succeeded' FOR UPDATE;
        IF v_captured IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PAYMENT_NOT_CAPTURED'; END IF;
        SET v_now = SYSDATE(6);
        IF p_action = 'request' THEN
            IF p_refund IS NOT NULL OR p_outcome IS NOT NULL OR p_amount IS NULL
               OR NOT REGEXP_LIKE(p_amount,'^[0-9]{1,12}([.][0-9]{1,2})?$','c')
               OR REGEXP_LIKE(p_amount,'[^0-9.]','c') OR p_reason IS NULL OR LENGTH(p_reason) = 0
               OR REGEXP_LIKE(p_reason,'[^A-Z0-9_]','c')
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_REFUND'; END IF;
            SET v_amount = CAST(p_amount AS DECIMAL(14,2));
            IF v_amount <= 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_REFUND'; END IF;
            SELECT COALESCE(SUM(amount_cny),0) INTO v_used FROM voltgrid.refunds
             WHERE payment_id = p_payment AND refund_state IN ('pending','succeeded');
            IF v_used + v_amount > v_captured
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFUND_LIMIT'; END IF;
            SET v_ref = UUID_SHORT();
            INSERT INTO voltgrid.refunds (refund_id,payment_id,refund_key,amount_cny,refund_state,requested_at,reason)
            VALUES (CAST(v_ref AS UNSIGNED),p_payment,p_key,v_amount,'pending',v_now,p_reason);
        ELSE
            IF p_refund IS NULL OR p_amount IS NOT NULL OR p_reason IS NOT NULL
               OR p_outcome IS NULL OR CAST(p_outcome AS BINARY) NOT IN ('succeeded','failed','canceled')
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_REFUND_OUTCOME'; END IF;
            SELECT refund_state INTO v_state FROM voltgrid.refunds
             WHERE refund_id = p_refund AND payment_id = p_payment FOR UPDATE;
            IF v_state IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFUND_NOT_FOUND'; END IF;
            IF v_state <> 'pending' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_REFUND_OUTCOME'; END IF;
            UPDATE voltgrid.refunds SET refund_state = p_outcome, resolved_at = v_now WHERE refund_id = p_refund;
            SET v_ref = p_refund;
        END IF;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'REFUND', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;


-- Source 04_SQL/04_Stored_Procedures/060_faults_and_clearance.sql
DELIMITER $$

CREATE PROCEDURE voltgrid.vg_lock_target(
    IN p_station INT UNSIGNED, IN p_port INT UNSIGNED, OUT p_scope INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    DECLARE v_station INT UNSIGNED;
    DECLARE v_port INT UNSIGNED;
    DECLARE v_guard INT UNSIGNED;
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE ports CURSOR FOR
        SELECT port_id FROM voltgrid.charging_ports
        WHERE station_id = p_scope AND (p_port IS NULL OR port_id = p_port) ORDER BY port_id;
    IF (p_station IS NULL) = (p_port IS NULL)
    THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_TARGET'; END IF;
    SET v_station = p_station;
    IF p_port IS NOT NULL THEN
        SELECT station_id INTO v_station FROM voltgrid.charging_ports WHERE port_id = p_port;
    END IF;
    SELECT station_id INTO p_scope FROM voltgrid.stations WHERE station_id = v_station FOR UPDATE;
    IF p_scope IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TARGET_NOT_FOUND'; END IF;
    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
        OPEN ports;
        next_port: LOOP
            FETCH ports INTO v_port;
            IF v_done THEN LEAVE next_port; END IF;
            SELECT port_id INTO v_guard FROM voltgrid.charging_ports WHERE port_id = v_port FOR UPDATE;
        END LOOP;
        CLOSE ports;
    END;
    IF p_port IS NOT NULL AND v_guard IS NULL
    THEN SIGNAL SQLSTATE '40001' SET MESSAGE_TEXT = 'GUARD_SCOPE_CHANGED'; END IF;
END$$

CREATE PROCEDURE voltgrid.vg_lock_target_vehicles(
    IN p_scope INT UNSIGNED, IN p_port INT UNSIGNED
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
BEGIN
    DECLARE v_vehicle INT UNSIGNED;
    DECLARE v_guard INT UNSIGNED;
    DECLARE v_session BIGINT UNSIGNED;
    DECLARE v_locked_session BIGINT UNSIGNED;
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE affected CURSOR FOR
      SELECT DISTINCT o.vehicle_id FROM voltgrid.charging_sessions s
      JOIN voltgrid.vehicle_ownerships o USING (ownership_id)
      JOIN voltgrid.charging_ports p ON p.port_id = s.port_id
      WHERE p.station_id = p_scope AND (p_port IS NULL OR s.port_id = p_port)
        AND s.session_state IN ('initiated','charging') ORDER BY o.vehicle_id;
    DECLARE sessions CURSOR FOR
      SELECT s.session_id FROM voltgrid.charging_sessions s JOIN voltgrid.charging_ports p USING (port_id)
      WHERE p.station_id = p_scope AND (p_port IS NULL OR s.port_id = p_port)
        AND s.session_state = 'charging' ORDER BY s.session_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    OPEN affected;
    next_vehicle: LOOP
        FETCH affected INTO v_vehicle;
        IF v_done THEN LEAVE next_vehicle; END IF;
        SELECT vehicle_id INTO v_guard FROM voltgrid.vehicles WHERE vehicle_id = v_vehicle FOR UPDATE;
    END LOOP;
    CLOSE affected;
    SET v_done = FALSE;
    OPEN sessions;
    next_session: LOOP
        FETCH sessions INTO v_session;
        IF v_done THEN LEAVE next_session; END IF;
        SELECT session_id INTO v_locked_session FROM voltgrid.charging_sessions
        WHERE session_id = v_session FOR UPDATE;
    END LOOP;
    CLOSE sessions;
END$$

CREATE PROCEDURE voltgrid.vg_fault(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_fault BIGINT UNSIGNED,
    IN p_station INT UNSIGNED, IN p_port INT UNSIGNED, IN p_class VARCHAR(24),
    IN p_occurred DATETIME(6), IN p_evidence VARCHAR(96) CHARACTER SET ascii
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'FAULT';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_scope INT UNSIGNED;
    DECLARE v_station INT UNSIGNED;
    DECLARE v_port INT UNSIGNED;
    DECLARE v_fault BIGINT UNSIGNED;
    DECLARE v_state VARCHAR(24);
    DECLARE v_open DATETIME(6);
    DECLARE v_kind VARCHAR(24);
    DECLARE v_detected_class VARCHAR(24);
    DECLARE v_now DATETIME(6);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_fault, p_station, p_port, p_class, p_occurred, p_evidence) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_actor_type NOT IN ('administrator','system') OR p_action IS NULL
           OR CAST(p_action AS BINARY) NOT IN ('record','acknowledge','escalate')
           OR p_evidence IS NULL OR LENGTH(p_evidence) = 0 OR REGEXP_LIKE(p_evidence,'[^A-Z0-9_:-]','c')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_FAULT'; END IF;
        IF p_action = 'record' THEN
            IF p_fault IS NOT NULL OR p_class IS NULL OR CAST(p_class AS BINARY) NOT IN ('nonblocking','blocking','critical')
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_FAULT'; END IF;
            SET v_station = p_station, v_port = p_port;
        ELSE
            IF p_station IS NOT NULL OR p_port IS NOT NULL OR p_occurred IS NOT NULL OR p_fault IS NULL
               OR (p_action = 'acknowledge' AND p_class IS NOT NULL) OR
                  (p_action = 'escalate' AND (p_class IS NULL OR CAST(p_class AS BINARY) NOT IN ('blocking','critical')))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_FAULT'; END IF;
            SELECT station_id,port_id INTO v_station,v_port FROM voltgrid.fault_events WHERE fault_id = p_fault;
            IF v_station IS NULL AND v_port IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FAULT_NOT_FOUND'; END IF;
        END IF;
        CALL voltgrid.vg_lock_target(v_station,v_port,v_scope);
        IF p_class = 'critical' THEN CALL voltgrid.vg_lock_target_vehicles(v_scope,v_port); END IF;
        SET v_now = SYSDATE(6);
        IF p_occurred IS NOT NULL AND p_occurred > v_now THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_OCCURRENCE'; END IF;
        IF p_class = 'critical' THEN
            -- Close already due sessions before attributing a new fault.
            UPDATE voltgrid.charging_sessions s JOIN voltgrid.charging_ports p ON p.port_id = s.port_id
               SET s.session_state = 'completed', s.terminal_at = s.authorized_until, s.end_reason = 'AUTHORIZED_END'
             WHERE p.station_id = v_scope AND (v_port IS NULL OR s.port_id = v_port)
               AND s.session_state = 'charging' AND s.authorized_until <= v_now;
        END IF;
        IF p_action = 'record' THEN
            SET v_fault = UUID_SHORT();
            INSERT INTO voltgrid.fault_events
               (fault_id,station_id,port_id,occurred_at,detected_at,detected_class,fault_state,description)
            VALUES (v_fault,v_station,v_port,p_occurred,v_now,p_class,'detected',p_evidence);
        ELSE
            SET v_fault = p_fault;
            SELECT fault_state,detected_class INTO v_state,v_detected_class
             FROM voltgrid.fault_events WHERE fault_id = p_fault FOR UPDATE;
            IF v_state = 'cleared' OR (p_action = 'acknowledge' AND v_state <> 'detected')
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_FAULT_TRANSITION'; END IF;
            IF p_action = 'acknowledge' THEN
                UPDATE voltgrid.fault_events SET fault_state = 'acknowledged' WHERE fault_id = p_fault;
            ELSE
                SELECT block_from,block_kind INTO v_open,v_kind FROM voltgrid.fault_blocks
                 WHERE fault_id = p_fault AND block_until IS NULL FOR UPDATE;
                IF v_kind = 'critical' OR v_kind = p_class OR (v_kind IS NULL AND v_detected_class = 'critical')
                THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_FAULT_ESCALATION'; END IF;
                IF v_open IS NOT NULL THEN
                    UPDATE voltgrid.fault_blocks SET block_until = v_now WHERE fault_id = p_fault AND block_from = v_open;
                END IF;
            END IF;
        END IF;
        IF p_class IN ('blocking','critical') THEN
            INSERT INTO voltgrid.fault_blocks (fault_id,block_from,block_kind) VALUES (v_fault,v_now,p_class);
        END IF;
        IF p_class = 'critical' THEN
            UPDATE voltgrid.charging_sessions s JOIN voltgrid.charging_ports p ON p.port_id = s.port_id
               SET s.session_state = 'interrupted',s.terminal_at = v_now,
                   s.primary_fault_id = v_fault,s.end_reason = 'CRITICAL_FAULT'
             WHERE p.station_id = v_scope AND (v_port IS NULL OR s.port_id = v_port) AND s.session_state = 'charging';
        END IF;
        CALL voltgrid.vg_audit(p_actor_type,p_actor,'FAULT',CAST(v_fault AS CHAR),'FAULT_EVIDENCE',p_key,p_evidence,v_now);
        SET v_ref = v_fault;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'FAULT', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

CREATE PROCEDURE voltgrid.vg_return_to_service(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_fault BIGINT UNSIGNED, IN p_safety_ref VARBINARY(96)
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'RETURN_TO_SERVICE';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_scope INT UNSIGNED;
    DECLARE v_station INT UNSIGNED;
    DECLARE v_port INT UNSIGNED;
    DECLARE v_state VARCHAR(24);
    DECLARE v_now DATETIME(6);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_fault, HEX(p_safety_ref)) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_actor_type <> 'administrator' OR p_fault IS NULL OR p_safety_ref IS NULL OR LENGTH(p_safety_ref) = 0
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CLEARANCE_DENIED'; END IF;
        SELECT station_id,port_id INTO v_station,v_port FROM voltgrid.fault_events WHERE fault_id = p_fault;
        IF v_station IS NULL AND v_port IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FAULT_NOT_FOUND'; END IF;
        CALL voltgrid.vg_lock_target(v_station,v_port,v_scope);
        SELECT fault_state INTO v_state FROM voltgrid.fault_events WHERE fault_id = p_fault FOR UPDATE;
        IF v_state NOT IN ('detected','acknowledged') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FAULT_ALREADY_CLEARED'; END IF;
        IF EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks WHERE fault_id = p_fault AND task_state = 'in_progress')
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LINKED_MAINTENANCE_ACTIVE'; END IF;
        SET v_now = SYSDATE(6);
        UPDATE voltgrid.fault_events SET fault_state = 'cleared',cleared_at = v_now WHERE fault_id = p_fault;
        UPDATE voltgrid.fault_blocks SET block_until = v_now WHERE fault_id = p_fault AND block_until IS NULL;
        IF EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks m LEFT JOIN voltgrid.charging_ports p ON p.port_id = m.port_id
             WHERE m.task_state = 'in_progress' AND (m.station_id = v_scope OR (p.station_id = v_scope AND (v_port IS NULL OR p.port_id = v_port))))
           OR EXISTS (SELECT 1 FROM voltgrid.fault_events f JOIN voltgrid.fault_blocks b USING (fault_id)
               LEFT JOIN voltgrid.charging_ports p ON p.port_id = f.port_id
              WHERE b.block_from <= v_now AND (b.block_until IS NULL OR b.block_until > v_now)
                AND (f.station_id = v_scope OR (p.station_id = v_scope AND (v_port IS NULL OR p.port_id = v_port))))
           OR NOT EXISTS (SELECT 1 FROM voltgrid.station_status_history WHERE station_id = v_scope
                AND effective_from <= v_now AND (effective_to IS NULL OR effective_to > v_now) AND admin_state = 'in_service')
           OR EXISTS (SELECT 1 FROM voltgrid.charging_ports p WHERE p.station_id = v_scope AND (v_port IS NULL OR p.port_id = v_port)
                 AND NOT EXISTS (SELECT 1 FROM voltgrid.port_status_history h WHERE h.port_id = p.port_id AND h.admin_state = 'in_service'
                   AND h.effective_from <= v_now AND (h.effective_to IS NULL OR h.effective_to > v_now)))
        THEN SET v_code = 'CLEARED_STILL_BLOCKED'; END IF;
        CALL voltgrid.vg_audit(p_actor_type,p_actor,'FAULT',CAST(p_fault AS CHAR),'CLEARANCE_EVIDENCE',p_key,
                               CONCAT('REF:',HEX(p_safety_ref)),v_now);
        SET v_ref = p_fault;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'FAULT', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;


-- Source 04_SQL/04_Stored_Procedures/061_maintenance.sql
DELIMITER $$

CREATE PROCEDURE voltgrid.vg_maintenance(
    IN p_key VARBINARY(96), IN p_actor_type VARCHAR(24), IN p_actor VARBINARY(96),
    IN p_action VARCHAR(24), IN p_task BIGINT UNSIGNED, IN p_station INT UNSIGNED,
    IN p_port INT UNSIGNED, IN p_tech INT UNSIGNED, IN p_fault BIGINT UNSIGNED,
    IN p_from DATETIME(6), IN p_to DATETIME(6), IN p_outcome VARCHAR(96) CHARACTER SET ascii
)
SQL SECURITY INVOKER
MODIFIES SQL DATA
main: BEGIN
    DECLARE v_owns_transaction BOOLEAN DEFAULT FALSE;
    DECLARE v_operation VARCHAR(32) DEFAULT 'MAINTENANCE';
    DECLARE v_code VARCHAR(32);
    DECLARE v_ref VARBINARY(96);
    DECLARE v_at DATETIME(6);
    DECLARE v_digest BINARY(32);
    DECLARE v_scope INT UNSIGNED;
    DECLARE v_station INT UNSIGNED;
    DECLARE v_port INT UNSIGNED;
    DECLARE v_tech INT UNSIGNED;
    DECLARE v_guard INT UNSIGNED;
    DECLARE v_state VARCHAR(24);
    DECLARE v_from DATETIME(6);
    DECLARE v_to DATETIME(6);
    DECLARE v_now DATETIME(6);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_owns_transaction THEN
            ROLLBACK AND NO CHAIN NO RELEASE;
        END IF;
        RESIGNAL;
    END;

    IF p_key IS NULL OR OCTET_LENGTH(p_key) = 0
       OR p_actor IS NULL OR OCTET_LENGTH(p_actor) = 0
       OR p_actor_type IS NULL
       OR CAST(p_actor_type AS BINARY) NOT IN ('customer', 'technician', 'administrator', 'system')
       OR @@SESSION.autocommit <> 1 OR @@SESSION.foreign_key_checks <> 1
       OR @@SESSION.time_zone <> '+00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_CALL_CONTEXT';
    END IF;

    SET v_digest = UNHEX(SHA2(CAST(JSON_ARRAY(p_actor_type, HEX(p_actor), p_action, p_task, p_station, p_port, p_tech, p_fault, p_from, p_to, p_outcome) AS CHAR), 256));
    -- One-transaction settings fail with error 1568 if a caller already owns a transaction.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION READ WRITE;
    SET v_owns_transaction = TRUE;
    CALL voltgrid.vg_claim(v_operation, p_key, v_digest, v_code, v_ref, v_at);
    IF v_code <> 'IN_FLIGHT' THEN
        COMMIT AND NO CHAIN NO RELEASE;
        SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 1 AS replayed;
        LEAVE main;
    END IF;

    SET v_code = 'OK';
    SAVEPOINT domain_effect;
    BEGIN
        DECLARE v_message VARCHAR(128);
        DECLARE EXIT HANDLER FOR SQLSTATE '45000'
        BEGIN
            GET STACKED DIAGNOSTICS CONDITION 1 v_message = MESSAGE_TEXT;
            IF v_message IS NULL OR NOT REGEXP_LIKE(v_message, '^[A-Z0-9_]{1,32}$', 'c') THEN
                RESIGNAL;
            END IF;
            ROLLBACK TO SAVEPOINT domain_effect;
            SET v_code = v_message, v_ref = NULL;
        END;

        IF p_action IS NULL OR CAST(p_action AS BINARY) NOT IN ('plan','assign','start','complete','abort','cancel')
           OR p_actor_type NOT IN ('administrator','technician')
           OR (p_actor_type = 'technician' AND p_action NOT IN ('start','complete','abort'))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_MAINTENANCE'; END IF;
        IF p_action = 'plan' THEN
            IF p_task IS NOT NULL OR p_from IS NULL OR p_to IS NULL OR p_to <= p_from OR p_outcome IS NOT NULL
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_MAINTENANCE_PLAN'; END IF;
            SET v_station = p_station, v_port = p_port, v_tech = p_tech, v_from = p_from, v_to = p_to;
        ELSE
            IF p_task IS NULL OR p_station IS NOT NULL OR p_port IS NOT NULL OR p_fault IS NOT NULL OR p_from IS NOT NULL OR p_to IS NOT NULL
               OR (p_action = 'assign' AND p_tech IS NULL) OR (p_action <> 'assign' AND p_tech IS NOT NULL)
               OR (p_action IN ('complete','abort','cancel') AND (p_outcome IS NULL OR LENGTH(p_outcome) = 0
                   OR REGEXP_LIKE(p_outcome,'[^A-Z0-9_:-]','c')))
               OR (p_action NOT IN ('complete','abort','cancel') AND p_outcome IS NOT NULL)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_MAINTENANCE'; END IF;
            SELECT station_id,port_id INTO v_station,v_port FROM voltgrid.maintenance_tasks WHERE task_id = p_task;
            IF v_station IS NULL AND v_port IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TASK_NOT_FOUND'; END IF;
        END IF;
        CALL voltgrid.vg_lock_target(v_station,v_port,v_scope);
        IF p_task IS NOT NULL THEN
            SELECT technician_id,planned_from,planned_until INTO v_tech,v_from,v_to
             FROM voltgrid.maintenance_tasks WHERE task_id = p_task;
        END IF;
        IF v_tech IS NOT NULL THEN
            SELECT technician_id INTO v_guard FROM voltgrid.technicians
             WHERE technician_id = IF(p_tech IS NULL, v_tech, LEAST(v_tech,p_tech)) FOR UPDATE;
            IF v_guard IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TECHNICIAN_NOT_FOUND'; END IF;
        END IF;
        IF p_tech IS NOT NULL AND (v_tech IS NULL OR v_tech <> p_tech) THEN
            SET v_guard = NULL;
            SELECT technician_id INTO v_guard FROM voltgrid.technicians
             WHERE technician_id = IF(v_tech IS NULL,p_tech,GREATEST(v_tech,p_tech)) FOR UPDATE;
            IF v_guard IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TECHNICIAN_NOT_FOUND'; END IF;
        END IF;
        IF p_actor_type = 'technician' AND (v_tech IS NULL OR p_actor <> CAST(v_tech AS CHAR))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MAINTENANCE_DENIED'; END IF;
        IF (p_action IN ('plan','assign') AND p_tech IS NOT NULL AND NOT EXISTS
            (SELECT 1 FROM voltgrid.technicians WHERE technician_id = p_tech AND active = 1))
           OR (p_action = 'start' AND v_tech IS NOT NULL AND NOT EXISTS
            (SELECT 1 FROM voltgrid.technicians WHERE technician_id = v_tech AND active = 1))
        THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TECHNICIAN_INACTIVE'; END IF;
        SET v_now = SYSDATE(6);
        IF p_action IN ('plan','start') THEN
            IF p_action = 'plan' AND v_from < v_now
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_MAINTENANCE_PLAN'; END IF;
            IF p_action = 'start' AND (v_now < v_from OR v_now >= v_to)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'OUTSIDE_MAINTENANCE_PLAN'; END IF;
            IF EXISTS (SELECT 1 FROM voltgrid.reservations r JOIN voltgrid.charging_ports p USING (port_id)
                WHERE p.station_id = v_scope AND (v_port IS NULL OR p.port_id = v_port)
                  AND r.booking_state = 'confirmed' AND r.booked_from + INTERVAL 15 MINUTE > v_now
                  AND r.booked_from < v_to AND r.booked_until > GREATEST(v_from,v_now))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MAINTENANCE_BOOKING_CONFLICT'; END IF;
            IF EXISTS (SELECT 1 FROM voltgrid.charging_sessions s JOIN voltgrid.charging_ports p USING (port_id)
                WHERE p.station_id = v_scope AND (v_port IS NULL OR p.port_id = v_port)
                  AND ((s.session_state = 'charging' AND (p_action = 'start'
                                                     OR (s.started_at < v_to AND s.authorized_until > v_from)))
                    OR (s.session_state = 'initiated' AND v_now < s.initiated_at + INTERVAL 2 MINUTE
                                                     AND v_from < s.initiated_at + INTERVAL 2 MINUTE)))
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MAINTENANCE_ACTIVE_CLAIM'; END IF;
        END IF;
        IF p_action = 'plan' THEN
            IF p_fault IS NOT NULL AND NOT EXISTS (SELECT 1 FROM voltgrid.fault_events WHERE fault_id = p_fault
                            AND station_id <=> v_station AND port_id <=> v_port)
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MAINTENANCE_FAULT_MISMATCH'; END IF;
            SET v_ref = UUID_SHORT();
            INSERT INTO voltgrid.maintenance_tasks
              (task_id,station_id,port_id,technician_id,fault_id,task_kind,task_state,planned_from,planned_until)
            VALUES (CAST(v_ref AS UNSIGNED),v_station,v_port,v_tech,p_fault,
                    IF(p_fault IS NULL,'preventive','corrective'),'planned',v_from,v_to);
        ELSE
            SELECT task_state INTO v_state FROM voltgrid.maintenance_tasks WHERE task_id = p_task FOR UPDATE;
            IF p_action IN ('assign','start','cancel') AND v_state <> 'planned'
               OR p_action IN ('complete','abort') AND v_state <> 'in_progress'
            THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INVALID_MAINTENANCE_STATE'; END IF;
            IF p_action = 'assign' THEN
                UPDATE voltgrid.maintenance_tasks SET technician_id = p_tech WHERE task_id = p_task;
            ELSEIF p_action = 'start' THEN
                IF v_tech IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TECHNICIAN_REQUIRED'; END IF;
                IF EXISTS (SELECT 1 FROM voltgrid.maintenance_tasks WHERE technician_id = v_tech
                           AND task_id <> p_task AND task_state = 'in_progress')
                THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TECHNICIAN_BUSY'; END IF;
                UPDATE voltgrid.maintenance_tasks SET task_state = 'in_progress', started_at = v_now WHERE task_id = p_task;
            ELSEIF p_action = 'cancel' THEN
                UPDATE voltgrid.maintenance_tasks SET task_state = 'canceled',outcome = p_outcome WHERE task_id = p_task;
            ELSE
                UPDATE voltgrid.maintenance_tasks SET task_state = IF(p_action = 'complete','completed','aborted'),
                          ended_at = v_now, outcome = p_outcome WHERE task_id = p_task;
            END IF;
            SET v_ref = p_task;
        END IF;
    END;
    SET v_at = SYSDATE(6);
    UPDATE voltgrid.operation_requests
       SET result_code = v_code, result_ref = v_ref, decided_at = v_at
     WHERE operation_code = v_operation AND request_key = p_key;
    CALL voltgrid.vg_audit(p_actor_type, p_actor, 'MAINTENANCE', COALESCE(v_ref,p_key),
                          v_operation, p_key, v_code, v_at);
    COMMIT AND NO CHAIN NO RELEASE;
    SELECT v_code AS result_code, v_ref AS result_ref, v_at AS decided_at, 0 AS replayed;
END$$

DELIMITER ;
