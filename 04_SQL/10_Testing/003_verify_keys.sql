-- Column order matters for composite keys.
SELECT table_name AS tbl, index_name AS idx,
       GROUP_CONCAT(column_name ORDER BY seq_in_index) AS key_columns
FROM information_schema.statistics
WHERE table_schema = DATABASE() AND non_unique = 0
GROUP BY table_name, index_name
ORDER BY table_name, index_name;

SELECT k.table_name AS tbl, k.constraint_name AS fk, k.column_name AS col,
       k.ordinal_position AS position_no, k.referenced_table_name AS parent_tbl,
       k.referenced_column_name AS parent_col, r.update_rule AS on_update_rule,
       r.delete_rule AS on_delete_rule, k.referenced_table_schema = DATABASE() AS local_parent
FROM information_schema.key_column_usage AS k
JOIN information_schema.referential_constraints AS r
  USING (constraint_schema, table_name, constraint_name)
WHERE k.constraint_schema = DATABASE()
ORDER BY k.table_name, k.constraint_name, k.ordinal_position;
