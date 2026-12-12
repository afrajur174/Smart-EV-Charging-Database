SELECT c.table_name AS tbl, c.column_name AS col, c.ordinal_position AS position_no,
       UPPER(c.column_type) AS sql_type, c.is_nullable AS nullable
FROM information_schema.columns AS c
JOIN information_schema.tables AS t USING (table_schema, table_name)
WHERE c.table_schema = DATABASE() AND t.table_type = 'BASE TABLE'
ORDER BY c.table_name, c.ordinal_position;
