-- VG07-21 Billed energy by region and calendar month
SELECT r.region_code,COUNT(*) issued_charges,SUM(ch.billed_kwh) billed_kwh
FROM charging_sessions c JOIN session_charges ch USING(session_id) JOIN charging_ports p USING(port_id) JOIN stations s USING(station_id) JOIN regions r USING(region_id)
WHERE c.initiated_at >= '2025-06-30 16:00:00' AND c.initiated_at < '2025-07-31 16:00:00'
GROUP BY r.region_code ORDER BY r.region_code;
