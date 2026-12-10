-- VG07-23 Gross annual charging utilization
WITH occupied AS (
 SELECT port_id,SUM(TIMESTAMPDIFF(SECOND,GREATEST(started_at,'2024-12-31 16:00:00'),LEAST(terminal_at,'2025-12-31 16:00:00'))) active_seconds
 FROM charging_sessions WHERE started_at<'2025-12-31 16:00:00' AND terminal_at>'2024-12-31 16:00:00' GROUP BY port_id
)
SELECT s.region_id,COUNT(*) port_count,ROUND(COALESCE(SUM(o.active_seconds),0)/3600,2) occupied_hours,
ROUND(COALESCE(SUM(o.active_seconds),0)*100/(COUNT(*)*365*86400),3) utilization_pct
FROM charging_ports p JOIN stations s USING(station_id) LEFT JOIN occupied o USING(port_id)
GROUP BY s.region_id ORDER BY s.region_id;
