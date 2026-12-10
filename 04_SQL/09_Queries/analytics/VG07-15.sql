-- VG07-15 Reservation cancellation by local weekday
SELECT WEEKDAY(booked_from+INTERVAL 8 HOUR)+1 weekday_monday_1,COUNT(*) requests,
SUM(booking_state='canceled') canceled,ROUND(100*AVG(booking_state='canceled'),2) cancellation_pct
FROM reservations GROUP BY weekday_monday_1 ORDER BY weekday_monday_1;
