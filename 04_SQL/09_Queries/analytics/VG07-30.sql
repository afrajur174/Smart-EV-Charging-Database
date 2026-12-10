-- VG07-30 Monthly cash and running net receipts
WITH flow AS (
 SELECT DATE_FORMAT(resolved_at+INTERVAL 8 HOUR,'%Y-%m') local_month,requested_amount signed_cash FROM payments WHERE payment_state='succeeded'
 UNION ALL
 SELECT DATE_FORMAT(resolved_at+INTERVAL 8 HOUR,'%Y-%m'),-amount_cny FROM refunds WHERE refund_state='succeeded'
), monthly AS (SELECT local_month,SUM(signed_cash) net_cny FROM flow GROUP BY local_month)
SELECT local_month,net_cny,SUM(net_cny) OVER(ORDER BY local_month ROWS UNBOUNDED PRECEDING) running_net_cny
FROM monthly ORDER BY local_month;
