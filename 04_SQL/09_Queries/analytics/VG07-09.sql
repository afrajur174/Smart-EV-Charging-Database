-- VG07-09 EV model and connector coverage
WITH fleet AS (SELECT model_id,COUNT(*) vehicles FROM vehicles GROUP BY model_id),
compatibility AS (SELECT model_id,COUNT(*) connectors FROM vehicle_model_connectors GROUP BY model_id)
SELECT m.model_code,COALESCE(f.vehicles,0) vehicles,COALESCE(c.connectors,0) compatible_connectors
FROM vehicle_models m LEFT JOIN fleet f USING(model_id) LEFT JOIN compatibility c USING(model_id) ORDER BY m.model_code;
