-- VG07-13 Fulfilled reservation-to-session join
SELECT booking_state,COUNT(*) requests,SUM(EXISTS (SELECT 1 FROM charging_sessions s WHERE s.reservation_id=r.reservation_id)) linked
FROM reservations r GROUP BY booking_state ORDER BY booking_state;
