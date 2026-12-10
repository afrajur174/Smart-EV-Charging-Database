-- VG07-37 Charging-to-cash outcome funnel
WITH paid AS (SELECT DISTINCT charge_session_id FROM payments WHERE payment_state='succeeded')
SELECT COUNT(*) initiated,COUNT(s.started_at) started,COUNT(c.session_id) charged,COUNT(p.charge_session_id) succeeded
FROM charging_sessions s LEFT JOIN session_charges c USING(session_id) LEFT JOIN paid p ON p.charge_session_id=c.session_id;
