-- VG07-04 Current station administrative state
SELECT r.region_code,h.admin_state,COUNT(*) stations
FROM station_status_history h JOIN stations s USING(station_id) JOIN regions r USING(region_id)
WHERE h.effective_to IS NULL GROUP BY r.region_code,h.admin_state ORDER BY r.region_code,h.admin_state;
