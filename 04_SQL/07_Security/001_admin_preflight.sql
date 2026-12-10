-- Administrative read-only preflight. Project principals must be absent on a clean install.
SELECT VERSION(), CURRENT_USER(), @@port, @@SESSION.foreign_key_checks,
       @@GLOBAL.log_bin, @@GLOBAL.log_bin_trust_function_creators,
       @@GLOBAL.mandatory_roles, @@GLOBAL.activate_all_roles_on_login;

SELECT User, Host, account_locked, plugin
FROM mysql.user
WHERE LEFT(User,5) = 'vg55_' OR User = ''
ORDER BY User, Host;

SELECT Host, User, Proxied_host, Proxied_user
FROM mysql.proxies_priv
WHERE LEFT(User,5) = 'vg55_' OR LEFT(Proxied_user,5) = 'vg55_'
ORDER BY User, Host, Proxied_user, Proxied_host;

SELECT ROUTINE_NAME FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'voltgrid' AND LEFT(ROUTINE_NAME,5) = 'vg55_';
SELECT TABLE_NAME FROM information_schema.VIEWS
WHERE TABLE_SCHEMA = 'voltgrid' AND LEFT(TABLE_NAME,5) = 'vg55_';
SELECT TRIGGER_NAME FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = 'voltgrid';
SHOW GRANTS FOR 'voltgrid_dev'@'localhost';
