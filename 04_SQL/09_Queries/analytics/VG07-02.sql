-- VG07-02 Station-size mix
WITH sizes AS (SELECT station_id, COUNT(port_id) port_count FROM stations LEFT JOIN charging_ports USING(station_id) GROUP BY station_id)
SELECT port_count, COUNT(*) stations FROM sizes GROUP BY port_count ORDER BY port_count;
