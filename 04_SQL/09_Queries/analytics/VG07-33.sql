-- VG07-33 Maintenance schedule adherence
SELECT task_kind,task_state,COUNT(*) tasks,
ROUND(AVG(TIMESTAMPDIFF(SECOND,planned_from,started_at))/60,2) mean_start_delay_minutes
FROM maintenance_tasks GROUP BY task_kind,task_state ORDER BY task_kind,task_state;
