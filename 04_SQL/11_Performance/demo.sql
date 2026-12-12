-- Open a fresh SQL tab on the loaded VoltGrid database.
-- All three questions use one read-only snapshot.
USE voltgrid;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION READ ONLY;

-- Which bookings actually led to a charging session?
SELECT r.booking_state, COUNT(*) AS bookings, COUNT(c.session_id) AS linked_sessions
FROM reservations AS r
LEFT JOIN charging_sessions AS c ON c.reservation_id = r.reservation_id
GROUP BY r.booking_state
ORDER BY r.booking_state;

-- Can we reproduce an issued amount from the specific assessment and tariff?
-- Joining on session_id alone could include a superseded assessment.
SELECT c.session_id, c.port_id, a.revision, a.accepted_kwh,
       t.rate_cny_per_kwh, b.amount_cny AS issued_cny,
       ROUND(a.accepted_kwh * t.rate_cny_per_kwh, 2) AS calculated_cny
FROM session_charges AS b
JOIN charging_sessions AS c ON c.session_id = b.session_id
JOIN session_energy_assessments AS a
  ON a.session_id = b.session_id AND a.revision = b.assessment_revision
JOIN tariff_versions AS t ON t.tariff_version_id = c.tariff_version_id
ORDER BY c.session_id
LIMIT 5;

-- How much of the network history does each W05 window cover?
-- The start is midnight on June 15 in UTC+8. Timestamps are stored in UTC.
SELECT COUNT(*) AS total_sessions,
       SUM(initiated_at >= '2025-06-14 16:00:00' AND initiated_at < '2025-06-15 16:00:00') AS one_day,
       SUM(initiated_at >= '2025-06-14 16:00:00' AND initiated_at < '2025-06-21 16:00:00') AS seven_days,
       SUM(initiated_at >= '2025-06-14 16:00:00' AND initiated_at < '2025-07-14 16:00:00') AS thirty_days
FROM charging_sessions;

ROLLBACK;
