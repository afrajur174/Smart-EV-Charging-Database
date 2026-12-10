-- VG07-22 Session meter evidence for a daily cohort
SELECT m.session_id,m.segment_no,COUNT(*) readings,MIN(m.cumulative_kwh) first_kwh,MAX(m.cumulative_kwh) final_kwh
FROM charging_sessions c JOIN session_energy_records m USING(session_id)
WHERE c.initiated_at >= '2025-06-14 16:00:00' AND c.initiated_at < '2025-06-15 16:00:00'
GROUP BY m.session_id,m.segment_no ORDER BY m.session_id,m.segment_no;
