-- VG07-05 Recorded port suspension hours
SELECT s.region_id,COUNT(DISTINCT h.port_id) affected_ports,
SUM(TIMESTAMPDIFF(SECOND,h.effective_from,h.effective_to)) suspended_seconds,
ROUND(SUM(TIMESTAMPDIFF(SECOND,h.effective_from,h.effective_to))/3600,2) port_hours
FROM port_status_history h JOIN charging_ports p USING(port_id) JOIN stations s USING(station_id)
WHERE h.admin_state<>'in_service' AND h.effective_to IS NOT NULL GROUP BY s.region_id ORDER BY s.region_id;
