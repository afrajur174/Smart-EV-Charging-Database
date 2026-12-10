WITH paid AS (SELECT DISTINCT charge_session_id FROM payments WHERE payment_state='succeeded')
SELECT DATE_FORMAT(c.issued_at+INTERVAL 8 HOUR,'%Y-%m') local_month,COUNT(*) uncaptured_charges,SUM(c.amount_cny) uncaptured_cny
FROM session_charges c LEFT JOIN paid p ON p.charge_session_id=c.session_id WHERE p.charge_session_id IS NULL
GROUP BY local_month ORDER BY local_month;
