-- VG07-39 Stations above regional mean volume
WITH site_activity AS (
 SELECT st.region_id,st.station_code,COUNT(c.session_id) sessions FROM stations st LEFT JOIN charging_ports p USING(station_id)
 LEFT JOIN charging_sessions c USING(port_id) GROUP BY st.region_id,st.station_code
)
SELECT a.region_id,a.station_code,a.sessions
FROM site_activity a WHERE a.sessions>(SELECT AVG(b.sessions) FROM site_activity b WHERE b.region_id=a.region_id)
ORDER BY a.region_id,a.sessions DESC,a.station_code;
