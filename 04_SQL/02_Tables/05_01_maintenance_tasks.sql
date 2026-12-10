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
