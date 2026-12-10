-- VG07-27 Capture attempts and posted amounts
SELECT m.method_code,p.payment_state,COUNT(*) attempts,SUM(p.requested_amount) attempted_cny,
SUM(IF(p.payment_state='succeeded',p.requested_amount,0)) captured_cny
FROM payments p JOIN payment_methods m USING(method_id)
GROUP BY m.method_code,p.payment_state ORDER BY m.method_code,p.payment_state;
