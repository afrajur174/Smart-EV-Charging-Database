-- VG07-31 Fault severity and clearing time
SELECT s.region_id,f.detected_class,COUNT(*) faults,SUM(f.cleared_at IS NULL) unresolved,
ROUND(AVG(TIMESTAMPDIFF(SECOND,f.detected_at,f.cleared_at))/60,2) mean_clear_minutes
FROM fault_events f LEFT JOIN charging_ports fp ON fp.port_id=f.port_id
JOIN stations s ON s.station_id=COALESCE(f.station_id,fp.station_id) GROUP BY s.region_id,f.detected_class ORDER BY s.region_id,f.detected_class;
