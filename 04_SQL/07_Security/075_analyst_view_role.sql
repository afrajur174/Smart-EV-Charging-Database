-- Give the locked view definer a default role for the same three tables it reads.
-- Analysts keep SELECT on the aggregate view only.
CREATE ROLE 'vg55_r_inventory_source'@'%';
GRANT SELECT ON voltgrid.regions TO 'vg55_r_inventory_source'@'%';
GRANT SELECT ON voltgrid.stations TO 'vg55_r_inventory_source'@'%';
GRANT SELECT ON voltgrid.charging_ports TO 'vg55_r_inventory_source'@'%';
GRANT 'vg55_r_inventory_source'@'%' TO 'vg55_owner'@'localhost';
SET DEFAULT ROLE 'vg55_r_inventory_source'@'%' TO 'vg55_owner'@'localhost';
