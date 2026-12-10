WITH cohort AS (
 SELECT * FROM fault_events WHERE detected_at >= '2025-05-31 16:00:00' AND detected_at < '2025-06-30 16:00:00'
), response AS (
 SELECT m.fault_id,COUNT(*) tasks,MIN(m.started_at) first_start
 FROM cohort f JOIN maintenance_tasks m ON m.fault_id=f.fault_id GROUP BY m.fault_id
)
SELECT s.region_id,f.detected_class,COUNT(*) faults,COALESCE(SUM(m.tasks),0) linked_tasks,
ROUND(AVG(TIMESTAMPDIFF(SECOND,f.detected_at,m.first_start))/60,2) mean_response_minutes
FROM cohort f LEFT JOIN charging_ports fp ON fp.port_id=f.port_id
JOIN stations s ON s.station_id=COALESCE(f.station_id,fp.station_id) LEFT JOIN response m USING(fault_id)
GROUP BY s.region_id,f.detected_class ORDER BY s.region_id,f.detected_class;
