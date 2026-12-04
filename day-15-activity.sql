SELECT transaction_id, account_id, 
ROUND(AVG(amount) OVER (PARTITION BY account_id), 2) AS promedio,
SUM(amount) OVER (PARTITION BY account_id
				  ORDER BY tx_timestamp, transaction_id
				  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS volumen_acumulado
FROM core.transactions
ORDER BY account_id, tx_timestamp, transaction_id;