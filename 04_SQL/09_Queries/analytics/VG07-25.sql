-- VG07-25 Meter anomaly workload
SELECT kind,material,disposition,COUNT(*) anomalies
FROM metering_anomalies GROUP BY kind,material,disposition ORDER BY kind,material,disposition;
