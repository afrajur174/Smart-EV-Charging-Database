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
