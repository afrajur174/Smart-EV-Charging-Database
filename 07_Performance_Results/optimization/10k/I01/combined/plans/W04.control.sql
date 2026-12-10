SELECT r.region_code,COUNT(*) issued_charges,SUM(ch.billed_kwh) billed_kwh
FROM charging_sessions c JOIN session_charges ch USING(session_id) JOIN charging_ports p USING(port_id) JOIN stations s USING(station_id) JOIN regions r USING(region_id)
WHERE DATE(c.initiated_at+INTERVAL 8 HOUR) >= '2025-07-01' AND DATE(c.initiated_at+INTERVAL 8 HOUR) < '2025-08-01'
GROUP BY r.region_code ORDER BY r.region_code;
