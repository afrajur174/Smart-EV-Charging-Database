-- VG07-17 Port appointment and walk-in timeline
SELECT session_id,initiated_at,started_at,terminal_at,session_state,reservation_id
FROM charging_sessions WHERE port_id=1 AND initiated_at >= '2025-06-30 16:00:00' AND initiated_at < '2025-12-31 16:00:00'
ORDER BY initiated_at,session_id;
