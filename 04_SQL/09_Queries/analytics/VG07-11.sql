-- VG07-11 Reservation outcomes by region
SELECT rg.region_code,COUNT(*) requests,SUM(r.booking_state='fulfilled') fulfilled,SUM(r.booking_state='expired') expired,
SUM(r.booking_state='canceled') canceled,SUM(r.booking_state='rejected') rejected,ROUND(100*AVG(r.booking_state='fulfilled'),2) fulfilled_pct
FROM reservations r JOIN charging_ports p USING(port_id) JOIN stations s USING(station_id) JOIN regions rg USING(region_id)
GROUP BY rg.region_code ORDER BY rg.region_code;
