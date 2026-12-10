-- VG07-18 Duration by connector and completion outcome
SELECT ct.connector_code,c.session_state,COUNT(*) started_sessions,ROUND(AVG(TIMESTAMPDIFF(SECOND,c.started_at,c.terminal_at))/60,2) mean_minutes,
MAX(TIMESTAMPDIFF(SECOND,c.started_at,c.terminal_at)) longest_seconds
FROM charging_sessions c JOIN charging_ports p USING(port_id) JOIN connector_types ct USING(connector_type_id)
WHERE c.started_at IS NOT NULL GROUP BY ct.connector_code,c.session_state ORDER BY ct.connector_code,c.session_state;
