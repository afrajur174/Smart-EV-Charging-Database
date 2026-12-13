-- Grant only reviewed entry points. The locked owner also needs EXECUTE on its own gateways.
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_booking TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_charging TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_charging TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_expire TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_meter TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_fault TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_assess_energy TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_issue_charge TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_payment TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_refund TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_ownership TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_deactivate TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_tariff TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_meter_review TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_maintenance TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_clearance TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_reservations TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_require_login TO 'vg55_owner'@'localhost';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_resolve_customer TO 'vg55_owner'@'localhost';

GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_booking TO 'vg55_r_customer'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_charging TO 'vg55_r_customer'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_charging TO 'vg55_r_ops'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_expire TO 'vg55_r_ops'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_meter TO 'vg55_r_ops'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_ops_fault TO 'vg55_r_ops'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_assess_energy TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_assess_energy TO 'vg55_r_ops'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_issue_charge TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_issue_charge TO 'vg55_r_ops'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_payment TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_payment TO 'vg55_r_finance'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_refund TO 'vg55_r_finance'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_ownership TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_deactivate TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_tariff TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_meter_review TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_maintenance TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_maintenance TO 'vg55_r_technician'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_admin_clearance TO 'vg55_r_admin'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_reservations TO 'vg55_r_customer'@'%';
GRANT SELECT ON voltgrid.vg55_analyst_inventory TO 'vg55_r_analyst'@'%';
GRANT SELECT ON voltgrid.vg55_audit_events TO 'vg55_r_auditor'@'%';

GRANT 'vg55_r_customer'@'%' TO 'vg55_customer'@'localhost';
SET DEFAULT ROLE 'vg55_r_customer'@'%' TO 'vg55_customer'@'localhost';

GRANT 'vg55_r_ops'@'%' TO 'vg55_ops'@'localhost';
SET DEFAULT ROLE 'vg55_r_ops'@'%' TO 'vg55_ops'@'localhost';

-- The second customer can book and read their reservations only.
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_booking TO 'vg55_r_booking'@'%';
GRANT EXECUTE ON PROCEDURE voltgrid.vg55_customer_reservations TO 'vg55_r_booking'@'%';
GRANT 'vg55_r_booking'@'%' TO 'vg55_customer_b'@'localhost';
SET DEFAULT ROLE 'vg55_r_booking'@'%' TO 'vg55_customer_b'@'localhost';

GRANT 'vg55_r_admin'@'%' TO 'vg55_admin'@'localhost';
SET DEFAULT ROLE 'vg55_r_admin'@'%' TO 'vg55_admin'@'localhost';

GRANT 'vg55_r_finance'@'%' TO 'vg55_finance'@'localhost';
SET DEFAULT ROLE 'vg55_r_finance'@'%' TO 'vg55_finance'@'localhost';

GRANT 'vg55_r_technician'@'%' TO 'vg55_technician'@'localhost';
SET DEFAULT ROLE 'vg55_r_technician'@'%' TO 'vg55_technician'@'localhost';

GRANT 'vg55_r_analyst'@'%' TO 'vg55_analyst'@'localhost';
SET DEFAULT ROLE 'vg55_r_analyst'@'%' TO 'vg55_analyst'@'localhost';

GRANT 'vg55_r_auditor'@'%' TO 'vg55_auditor'@'localhost';
SET DEFAULT ROLE 'vg55_r_auditor'@'%' TO 'vg55_auditor'@'localhost';
