-- Synthetic customers and two ports in a private test instance.
USE voltgrid;
SET @t = '2020-01-01 00:00:00';
INSERT INTO regions VALUES (1,'R1','North'),(2,'R2','Empty');
INSERT INTO operators VALUES (1,'OP','Demo operator');
INSERT INTO connector_types VALUES (1,'AC','ac','Demo AC');
INSERT INTO users VALUES (1,'VG55_CUSTOMER','Customer A','active',@t),
                         (2,'VG55_CUSTOMER_B','Customer B','active',@t);
INSERT INTO vehicle_models VALUES (1,'M1','Demo',60);
INSERT INTO stations VALUES (1,'S1',1,1,'Test','Site',@t);
INSERT INTO vehicle_model_connectors VALUES (1,1,11);
INSERT INTO vehicles VALUES (1,'V1',1,@t),(2,'V2',1,@t);
INSERT INTO charging_ports VALUES (1,1,'P1',1,11,@t),(2,1,'P2',1,22,@t);
INSERT INTO station_status_history VALUES (1,@t,NULL,'in_service','Test');
INSERT INTO vehicle_ownerships VALUES (1,1,1,@t,NULL),(2,2,2,@t,NULL);
INSERT INTO port_status_history VALUES (1,@t,NULL,'in_service','Test'),
                                       (2,@t,NULL,'in_service','Test');
