-- VG07-20 Busiest stations within each region
WITH activity AS (SELECT s.region_id,s.station_code,COUNT(*) sessions FROM charging_sessions c JOIN charging_ports p USING(port_id) JOIN stations s USING(station_id) GROUP BY s.region_id,s.station_code),
ranked AS (SELECT activity.*,DENSE_RANK() OVER(PARTITION BY region_id ORDER BY sessions DESC) demand_rank FROM activity)
SELECT region_id,station_code,sessions,demand_rank FROM ranked WHERE demand_rank<=5 ORDER BY region_id,demand_rank,station_code;
