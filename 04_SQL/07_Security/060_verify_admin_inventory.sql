-- Non-sensitive post-provisioning evidence. Do not run SHOW CREATE USER.
SELECT User, Host, account_locked, ssl_type
FROM mysql.user
WHERE LEFT(User,5) = 'vg55_' ORDER BY User, Host;

SELECT FROM_USER, FROM_HOST, TO_USER, TO_HOST, WITH_ADMIN_OPTION
FROM mysql.role_edges
WHERE LEFT(FROM_USER,5) = 'vg55_' OR LEFT(TO_USER,5) = 'vg55_'
ORDER BY TO_USER, FROM_USER;
SELECT USER, HOST, DEFAULT_ROLE_USER, DEFAULT_ROLE_HOST
FROM mysql.default_roles
WHERE LEFT(USER,5) = 'vg55_' ORDER BY USER, DEFAULT_ROLE_USER;

SHOW GRANTS FOR 'voltgrid_dev'@'localhost';
SHOW GRANTS FOR 'vg55_owner'@'localhost';
SHOW GRANTS FOR 'vg55_admin'@'localhost' USING 'vg55_r_admin'@'%';
SHOW GRANTS FOR 'vg55_ops'@'localhost' USING 'vg55_r_ops'@'%';
SHOW GRANTS FOR 'vg55_finance'@'localhost' USING 'vg55_r_finance'@'%';
SHOW GRANTS FOR 'vg55_customer'@'localhost' USING 'vg55_r_customer'@'%';
SHOW GRANTS FOR 'vg55_customer_b'@'localhost' USING 'vg55_r_booking'@'%';
SHOW GRANTS FOR 'vg55_technician'@'localhost' USING 'vg55_r_technician'@'%';
SHOW GRANTS FOR 'vg55_analyst'@'localhost' USING 'vg55_r_analyst'@'%';
SHOW GRANTS FOR 'vg55_auditor'@'localhost' USING 'vg55_r_auditor'@'%';
