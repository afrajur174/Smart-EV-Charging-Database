-- VG07-03 Connector and rated-power inventory
SELECT c.mode,c.connector_code,COUNT(p.port_id) ports,MIN(p.rated_kw) minimum_kw,ROUND(AVG(p.rated_kw),2) mean_kw,MAX(p.rated_kw) maximum_kw
FROM connector_types c LEFT JOIN charging_ports p USING(connector_type_id) GROUP BY c.mode,c.connector_code ORDER BY c.mode,c.connector_code;
