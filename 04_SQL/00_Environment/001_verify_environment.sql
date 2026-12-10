-- Read-only. Run on the existing SQLTools connection and review every result set.
SELECT VERSION() AS server_version,
       @@version_comment AS server_distribution,
       @@GLOBAL.default_storage_engine AS global_default_storage_engine,
       @@SESSION.default_storage_engine AS session_default_storage_engine,
       @@GLOBAL.character_set_server AS server_character_set,
       @@GLOBAL.collation_server AS server_collation,
       @@SESSION.sql_mode AS session_sql_mode,
       @@GLOBAL.sql_mode AS global_sql_mode,
       @@SESSION.time_zone AS session_time_zone,
       @@GLOBAL.time_zone AS global_time_zone,
       @@system_time_zone AS system_time_zone,
       @@SESSION.transaction_isolation AS session_isolation,
       @@GLOBAL.innodb_buffer_pool_size AS buffer_pool_bytes,
       @@GLOBAL.performance_schema AS performance_schema_enabled,
       @@GLOBAL.lower_case_table_names AS lower_case_table_names;

SELECT ENGINE, SUPPORT
FROM INFORMATION_SCHEMA.ENGINES
WHERE ENGINE = 'InnoDB';

SELECT COLLATION_NAME, CHARACTER_SET_NAME
FROM INFORMATION_SCHEMA.COLLATIONS
WHERE COLLATION_NAME IN ('utf8mb4_0900_ai_ci', 'ascii_bin')
ORDER BY COLLATION_NAME;
