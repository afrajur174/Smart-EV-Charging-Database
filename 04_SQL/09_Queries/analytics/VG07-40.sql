-- VG07-40 Settlement backlog and synthetic anomalies
WITH latest AS (
 SELECT a.*,ROW_NUMBER() OVER(PARTITION BY session_id ORDER BY revision DESC) rn FROM session_energy_assessments a
)
SELECT CASE WHEN c.terminal_at >= '2025-12-01 00:00:00' THEN 'December cohort' ELSE 'Earlier cohort' END age_cohort,
COUNT(*) open_sessions,SUM(EXISTS(SELECT 1 FROM metering_anomalies m WHERE m.session_id=a.session_id AND m.material=1)) material_anomaly
FROM latest a JOIN charging_sessions c USING(session_id)
WHERE a.rn=1 AND a.validation_state='under_review' GROUP BY age_cohort ORDER BY age_cohort;
