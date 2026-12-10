CREATE INDEX `ix_vg09_booking_port_date_state` ON `reservations` (`port_id`,`booked_from`,`booking_state`) INVISIBLE;
