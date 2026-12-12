-- Optional workaround for SEC-ANALYST-READ on the original restore.
-- Apply once as the administrator after 12_Export/02_admin_security.sql.
-- The role can call a fixed aggregate. It gets no base-table privileges.
CREATE DEFINER = 'vg55_owner'@'localhost' PROCEDURE voltgrid.vg55_regional_inventory()
    READS SQL DATA
    SQL SECURITY DEFINER
    SELECT r.region_code,
           COUNT(DISTINCT s.station_id) AS station_count,
           COUNT(p.port_id) AS port_count,
           COALESCE(SUM(p.rated_kw), 0) AS total_rated_kw
      FROM voltgrid.regions AS r
      LEFT JOIN voltgrid.stations AS s ON s.region_id = r.region_id
      LEFT JOIN voltgrid.charging_ports AS p ON p.station_id = s.station_id
     GROUP BY r.region_code
     ORDER BY r.region_code;

GRANT EXECUTE ON PROCEDURE voltgrid.vg55_regional_inventory TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_regional_inventory TO 'vg55_r_analyst'@'%';
