SELECT tc.table_name AS tbl, tc.constraint_name AS check_name, tc.enforced AS active,
       cc.check_clause AS expression_text
FROM information_schema.table_constraints AS tc
JOIN information_schema.check_constraints AS cc USING (constraint_schema, constraint_name)
WHERE tc.constraint_schema = DATABASE() AND tc.constraint_type = 'CHECK'
ORDER BY tc.table_name, tc.constraint_name;
