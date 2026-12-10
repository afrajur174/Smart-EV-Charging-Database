-- VG07-34 June fault-to-maintenance response
WITH response AS (SELECT fault_id,COUNT(*) tasks,MIN(started_at) first_start FROM maintenance_tasks WHERE fault_id IS NOT NULL GROUP BY fault_id)
SELECT s.region_id,f.detected_class,COUNT(*) faults,COALESCE(SUM(m.tasks),0) linked_tasks,
ROUND(AVG(TIMESTAMPDIFF(SECOND,f.detected_at,m.first_start))/60,2) mean_response_minutes
FROM fault_events f LEFT JOIN charging_ports fp ON fp.port_id=f.port_id
JOIN stations s ON s.station_id=COALESCE(f.station_id,fp.station_id) LEFT JOIN response m USING(fault_id)
WHERE f.detected_at >= '2025-05-31 16:00:00' AND f.detected_at < '2025-06-30 16:00:00'
GROUP BY s.region_id,f.detected_class ORDER BY s.region_id,f.detected_class;
