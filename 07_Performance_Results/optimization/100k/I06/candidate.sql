CREATE INDEX `ix_vg09_payment_state_date_cover` ON `payments` (`payment_state`,`resolved_at`,`charge_session_id`,`requested_amount`) INVISIBLE;
