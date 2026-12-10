-- VG07-08 Ownership transfers through the year
WITH history AS (SELECT valid_from,ROW_NUMBER() OVER(PARTITION BY vehicle_id ORDER BY valid_from,ownership_id) sequence_no FROM vehicle_ownerships)
SELECT DATE_FORMAT(valid_from+INTERVAL 8 HOUR,'%Y-%m') local_month,COUNT(*) transfers
FROM history WHERE sequence_no>1 GROUP BY local_month ORDER BY local_month;
