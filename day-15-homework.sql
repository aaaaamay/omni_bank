SELECT t.transaction_id, a.account_id, a.currency,
ROUND(AVG(t.amount) OVER (PARTITION BY account_id), 2) AS promedio,
ROUND(AVG(t.amount) OVER (PARTITION BY currency), 2) AS promedio_moneda,
SUM(t.amount) OVER (PARTITION BY account_id
				  ORDER BY tx_timestamp, transaction_id
				  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS volumen_acumulado
FROM core.transactions t LEFT JOIN core.accounts a USING (account_id)
ORDER BY a.account_id, t.tx_timestamp, t.transaction_id;