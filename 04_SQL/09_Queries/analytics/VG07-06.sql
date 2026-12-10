-- VG07-06 Eligibility and registrations by month
SELECT DATE_FORMAT(registered_at+INTERVAL 8 HOUR,'%Y-%m') local_month,eligibility,COUNT(*) users
FROM users GROUP BY local_month,eligibility ORDER BY local_month,eligibility;
