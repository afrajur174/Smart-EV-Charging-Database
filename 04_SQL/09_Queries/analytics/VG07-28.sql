-- VG07-28 Regional payment and refund reconciliation
WITH refunded AS (SELECT payment_id,SUM(amount_cny) refund_cny FROM refunds WHERE refund_state='succeeded' GROUP BY payment_id)
SELECT r.region_code,COUNT(*) captures,SUM(p.requested_amount) captured_cny,COALESCE(SUM(f.refund_cny),0) refunded_cny,
SUM(p.requested_amount-COALESCE(f.refund_cny,0)) net_cny
FROM payments p JOIN charging_sessions c ON c.session_id=p.charge_session_id JOIN charging_ports cp USING(port_id)
JOIN stations s USING(station_id) JOIN regions r USING(region_id) LEFT JOIN refunded f USING(payment_id)
WHERE p.payment_state='succeeded' AND p.resolved_at >= '2025-06-30 16:00:00' AND p.resolved_at < '2025-09-30 16:00:00'
GROUP BY r.region_code ORDER BY r.region_code;
