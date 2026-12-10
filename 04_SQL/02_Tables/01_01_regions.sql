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
