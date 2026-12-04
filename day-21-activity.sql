CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE VIEW analytics.vw_customer_activity AS
SELECT a.account_id, a.account_number, a.currency, a.is_active, 
    COALESCE(COUNT(t.transaction_id), 0) AS tx_count,
    COALESCE(SUM(t.amount), 0) AS gross_volume
FROM core.accounts a
LEFT JOIN core.transactions t USING (account_id)
GROUP BY a.account_id, a.account_number, a.currency, a.is_active;

SELECT * FROM analytics.vw_customer_activity
ORDER BY account_number;

DROP MATERIALIZED VIEW IF EXISTS analytics.mv_monthly_account_volume;

CREATE MATERIALIZED VIEW analytics.mv_monthly_account_volume AS
SELECT a.account_id, a.account_number, 
    date_trunc('month', t.tx_timestamp)::date AS tx_month, 
    COUNT(t.transaction_id) AS tx_count,
    SUM(t.amount) AS gross_volume
FROM core.transactions t 
JOIN core.accounts a USING (account_id)
GROUP BY a.account_id, a.account_number, date_trunc('month', t.tx_timestamp);

CREATE UNIQUE INDEX idx_mv_monthly_account_volume_unique ON analytics.mv_monthly_account_volume (account_id, tx_month);

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;

SELECT * FROM analytics.mv_monthly_account_volume
ORDER BY account_number, tx_month;

SELECT SUM(tx_count) AS total_transacciones_materializadas,
    SUM(gross_volume) AS volumen_total_materializado
FROM analytics.mv_monthly_account_volume;