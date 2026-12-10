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
