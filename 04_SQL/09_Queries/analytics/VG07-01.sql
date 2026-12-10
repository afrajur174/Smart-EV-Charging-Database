-- VG07-01 Regional infrastructure inventory
SELECT r.region_code, COUNT(DISTINCT s.station_id) stations, COUNT(p.port_id) ports, COALESCE(SUM(p.rated_kw),0) rated_kw
FROM regions r LEFT JOIN stations s USING(region_id) LEFT JOIN charging_ports p USING(station_id)
GROUP BY r.region_code ORDER BY r.region_code;
