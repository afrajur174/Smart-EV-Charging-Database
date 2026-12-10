-- VG07-10 Customer charging history
SELECT s.session_id,s.initiated_at,s.session_state,p.port_code,o.vehicle_id
FROM vehicle_ownerships o JOIN charging_sessions s USING(ownership_id) JOIN charging_ports p USING(port_id)
WHERE o.user_id=1 AND s.initiated_at >= '2025-06-30 16:00:00' AND s.initiated_at < '2025-12-31 16:00:00'
ORDER BY s.initiated_at,s.session_id;
