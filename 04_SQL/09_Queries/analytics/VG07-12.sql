-- VG07-12 Lead time by outcome
SELECT booking_state,COUNT(*) requests,MIN(TIMESTAMPDIFF(MINUTE,requested_at,booked_from)) minimum_minutes,
ROUND(AVG(TIMESTAMPDIFF(MINUTE,requested_at,booked_from)),2) mean_minutes,
MAX(TIMESTAMPDIFF(MINUTE,requested_at,booked_from)) maximum_minutes
FROM reservations GROUP BY booking_state ORDER BY booking_state;
