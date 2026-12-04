SELECT transaction_id, account_id, amount,
    SUM(amount) OVER (PARTITION BY account_id ORDER BY tx_timestamp, transaction_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS suma,
    ROUND(AVG(amount) OVER (PARTITION BY account_id ORDER BY tx_timestamp, transaction_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW EXCLUDE CURRENT ROW), 2) AS promedio
FROM core.transactions;