-- VG07-38 Receipt correlation by event category
SELECT a.target_type,COUNT(*) audit_events,COUNT(o.request_key) linked_receipts
FROM audit_logs a LEFT JOIN operation_requests o ON o.operation_code=CONCAT('SIM_',a.action_code) AND o.request_key=a.correlation_key
GROUP BY a.target_type ORDER BY a.target_type;
