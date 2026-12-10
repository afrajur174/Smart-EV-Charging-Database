CREATE INDEX `ix_vg09_charge_issued_cover` ON `session_charges` (`issued_at`,`amount_cny`,`billed_kwh`) INVISIBLE;
