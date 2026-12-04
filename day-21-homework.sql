SELECT indexrelid::regclass AS indice, indisunique AS es_unico
FROM pg_index i 
JOIN pg_class c ON c.oid = i.indexrelid
JOIN pg_namespace n ON n.nspname = c.relnamespace::regname
WHERE c.relname = 'mv_monthly_account_volume' AND n.nspname = 'analytics';

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;

SELECT tx_month, COUNT(tx_count) AS active_accounts,
    SUM(tx_count) AS total_transactions, SUM(gross_volume) AS total_volume
FROM analytics.mv_monthly_account_volume
GROUP BY tx_month
ORDER BY tx_month;

SELECT date_trunc('month', tx_timestamp)::date AS tx_month, 
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_volume
FROM core.transactions
GROUP BY date_trunc('month', tx_timestamp)
ORDER BY tx_month;

SELECT COUNT(*) AS total_accounts 
FROM analytics.vw_customer_activity;