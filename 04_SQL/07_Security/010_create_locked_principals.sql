-- Requires explicit approval. Keep all accounts locked until their reviewed activation.
CREATE ROLE 'vg55_r_admin'@'%',
            'vg55_r_ops'@'%',
            'vg55_r_finance'@'%',
            'vg55_r_customer'@'%',
            'vg55_r_booking'@'%',
            'vg55_r_technician'@'%',
            'vg55_r_analyst'@'%',
            'vg55_r_auditor'@'%';

CREATE USER 'vg55_owner'@'localhost' ACCOUNT LOCK;
CREATE USER 'vg55_admin'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_ops'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_finance'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_customer'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_customer_b'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_technician'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_analyst'@'localhost' REQUIRE SSL ACCOUNT LOCK;
CREATE USER 'vg55_auditor'@'localhost' REQUIRE SSL ACCOUNT LOCK;
