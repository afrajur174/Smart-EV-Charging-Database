-- VG07-16 Regional monthly charging volume
SELECT r.region_code,DATE_FORMAT(c.initiated_at+INTERVAL 8 HOUR,'%Y-%m') local_month,
COUNT(*) sessions,COUNT(c.started_at) started,SUM(c.session_state='interrupted') interrupted
FROM charging_sessions c JOIN charging_ports p USING(port_id) JOIN stations s USING(station_id) JOIN regions r USING(region_id)
WHERE c.initiated_at >= '2025-03-31 16:00:00' AND c.initiated_at < '2025-06-30 16:00:00'
GROUP BY r.region_code,local_month ORDER BY r.region_code,local_month;
