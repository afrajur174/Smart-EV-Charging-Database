-- VG07-14 March reservation outcomes for one station
SELECT r.booking_state,COUNT(*) requests FROM charging_ports p JOIN reservations r USING(port_id)
WHERE p.station_id=1 AND r.booked_from >= '2025-02-28 16:00:00' AND r.booked_from < '2025-03-31 16:00:00'
GROUP BY r.booking_state ORDER BY r.booking_state;
