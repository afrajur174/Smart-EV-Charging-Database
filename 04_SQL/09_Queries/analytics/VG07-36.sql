-- VG07-36 Month-over-month session change
WITH monthly AS (SELECT DATE_FORMAT(initiated_at+INTERVAL 8 HOUR,'%Y-%m') local_month,COUNT(*) sessions FROM charging_sessions GROUP BY local_month),
compared AS (SELECT monthly.*,LAG(sessions) OVER(ORDER BY local_month) previous_sessions FROM monthly)
SELECT local_month,sessions,previous_sessions,sessions-previous_sessions change_count,
ROUND(100*(sessions-previous_sessions)/NULLIF(previous_sessions,0),2) change_pct FROM compared ORDER BY local_month;
