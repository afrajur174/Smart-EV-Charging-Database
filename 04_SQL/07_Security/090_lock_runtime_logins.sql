-- Approved recovery action only. Stop clients and end active project runtime sessions.
-- Locking prevents new authentication. The object owner remains locked.
ALTER USER 'vg55_admin'@'localhost' ACCOUNT LOCK;
ALTER USER 'vg55_ops'@'localhost' ACCOUNT LOCK;
ALTER USER 'vg55_finance'@'localhost' ACCOUNT LOCK;
ALTER USER 'vg55_customer'@'localhost' ACCOUNT LOCK;
ALTER USER 'vg55_customer_b'@'localhost' ACCOUNT LOCK;
ALTER USER 'vg55_technician'@'localhost' ACCOUNT LOCK;
ALTER USER 'vg55_analyst'@'localhost' ACCOUNT LOCK;
ALTER USER 'vg55_auditor'@'localhost' ACCOUNT LOCK;
