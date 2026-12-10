-- VG07-07 Current EV ownership distribution
WITH ownership AS (SELECT u.user_id, COUNT(v.ownership_id) vehicle_count FROM users u LEFT JOIN vehicle_ownerships v ON v.user_id=u.user_id AND v.valid_to IS NULL GROUP BY u.user_id)
SELECT vehicle_count,COUNT(*) customers,SUM(vehicle_count) vehicles FROM ownership GROUP BY vehicle_count ORDER BY vehicle_count;
