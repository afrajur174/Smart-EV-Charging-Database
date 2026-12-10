-- VG07-35 Stations with recurring critical faults
SELECT s.station_code,COUNT(*) critical_faults
FROM fault_events f LEFT JOIN charging_ports fp ON fp.port_id=f.port_id
JOIN stations s ON s.station_id=COALESCE(f.station_id,fp.station_id) WHERE f.detected_class='critical'
GROUP BY s.station_code HAVING COUNT(*)>=5 ORDER BY critical_faults DESC,s.station_code;
