-- Layer 9 is the full 32-table schema, before optional performance indexes.
SELECT
    (SELECT COUNT(*) FROM information_schema.tables
     WHERE table_schema = DATABASE() AND table_type = 'BASE TABLE') AS base_tables,
    (SELECT COUNT(DISTINCT table_name, index_name) FROM information_schema.statistics
     WHERE table_schema = DATABASE()) AS indexes_total,
    SUM(constraint_type = 'PRIMARY KEY') AS primary_keys,
    SUM(constraint_type = 'UNIQUE') AS unique_keys,
    SUM(constraint_type = 'FOREIGN KEY') AS foreign_keys,
    SUM(constraint_type = 'CHECK' AND enforced = 'YES') AS enforced_checks
FROM information_schema.table_constraints
WHERE constraint_schema = DATABASE();
