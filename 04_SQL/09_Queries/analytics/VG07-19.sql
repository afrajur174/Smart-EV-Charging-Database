-- VG07-19 Hourly demand and daily fare class
SELECT HOUR(initiated_at+INTERVAL 8 HOUR) local_hour,IF(reservation_id IS NULL,'walk_in','booked') admission,
COUNT(*) sessions FROM charging_sessions GROUP BY local_hour,admission ORDER BY local_hour,admission;
