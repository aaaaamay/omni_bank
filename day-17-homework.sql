SELECT transaction_id, account_id, amount, 
    SUM(amount) OVER (ORDER BY tx_timestamp, transaction_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rows_total,
    SUM(amount) OVER (ORDER BY tx_timestamp, transaction_id RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW ) AS range_total
FROM core.transactions;

WITH sales (id, sold_at, amount) AS (VALUES 
    (1, DATE '2026-09-01', 10::numeric),
    (2, DATE '2026-09-01', 20::numeric),
    (3, DATE '2026-09-02', 30::numeric)
)

SELECT id, amount,
    SUM(amount) OVER (ORDER BY sold_at ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rows_total, 
    SUM(amount) OVER (ORDER BY sold_at RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS range_total
FROM sales ORDER BY id;