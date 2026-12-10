-- Preserve the four-column aggregate and its existing definer and role grant.
ALTER ALGORITHM = TEMPTABLE DEFINER = 'vg55_owner'@'localhost' SQL SECURITY DEFINER
VIEW voltgrid.vg55_analyst_inventory AS
SELECT inventory_totals.region_code, inventory_totals.station_count,
       inventory_totals.port_count, inventory_totals.total_rated_kw
  FROM (
    SELECT r.region_code, COUNT(DISTINCT s.station_id) AS station_count,
           COUNT(p.port_id) AS port_count, COALESCE(SUM(p.rated_kw),0) AS total_rated_kw
      FROM voltgrid.regions AS r
      LEFT JOIN voltgrid.stations AS s ON s.region_id = r.region_id
      LEFT JOIN voltgrid.charging_ports AS p ON p.station_id = s.station_id
     GROUP BY r.region_code
  ) AS inventory_totals;
