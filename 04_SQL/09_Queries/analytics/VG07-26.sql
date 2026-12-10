-- VG07-26 Issued revenue by region and tariff family
SELECT r.region_code,t.connector_type_id,COUNT(*) charges,SUM(ch.billed_kwh) billed_kwh,SUM(ch.amount_cny) issued_cny
FROM session_charges ch JOIN charging_sessions c USING(session_id) JOIN charging_ports p USING(port_id)
JOIN stations s USING(station_id) JOIN regions r USING(region_id) JOIN tariff_versions v USING(tariff_version_id) JOIN tariffs t USING(tariff_id)
WHERE ch.issued_at >= '2024-12-31 16:00:00' AND ch.issued_at < '2025-03-31 16:00:00'
GROUP BY r.region_code,t.connector_type_id ORDER BY r.region_code,t.connector_type_id;
