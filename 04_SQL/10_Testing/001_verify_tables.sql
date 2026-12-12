SELECT t.table_name AS tbl, t.engine AS storage_engine, t.table_collation AS collation_name,
       s.default_collation_name AS schema_collation
FROM information_schema.tables AS t
JOIN information_schema.schemata AS s ON s.schema_name = t.table_schema
WHERE t.table_schema = DATABASE() AND t.table_type = 'BASE TABLE'
ORDER BY t.table_name;
