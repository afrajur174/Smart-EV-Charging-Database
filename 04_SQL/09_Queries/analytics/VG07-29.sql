-- VG07-29 Uncaptured issued charges by month
SELECT DATE_FORMAT(c.issued_at+INTERVAL 8 HOUR,'%Y-%m') local_month,COUNT(*) uncaptured_charges,SUM(c.amount_cny) uncaptured_cny
FROM session_charges c WHERE NOT EXISTS (SELECT 1 FROM payments p WHERE p.charge_session_id=c.session_id AND p.payment_state='succeeded')
GROUP BY local_month ORDER BY local_month;
