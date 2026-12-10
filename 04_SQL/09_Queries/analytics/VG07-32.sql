-- VG07-32 Technician maintenance workload
SELECT t.home_region_id,t.technician_code,COUNT(m.task_id) tasks,
SUM(IF(m.task_state='completed',1,0)) completed,COALESCE(SUM(TIMESTAMPDIFF(SECOND,m.started_at,m.ended_at)),0) work_seconds
FROM technicians t LEFT JOIN maintenance_tasks m USING(technician_id)
GROUP BY t.home_region_id,t.technician_code ORDER BY t.home_region_id,t.technician_code;
