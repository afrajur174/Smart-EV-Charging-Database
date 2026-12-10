-- VG07-24 Latest assessment disposition
WITH ordered AS (SELECT a.*,ROW_NUMBER() OVER(PARTITION BY session_id ORDER BY revision DESC) rn FROM session_energy_assessments a)
SELECT validation_state,COUNT(*) sessions,COALESCE(SUM(accepted_kwh),0) accepted_kwh
FROM ordered WHERE rn=1 GROUP BY validation_state ORDER BY validation_state;
