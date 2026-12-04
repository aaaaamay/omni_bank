WITH volumen_mensual AS (
    SELECT a.account_number, a.currency, date_trunc('month', t.tx_timestamp)::date AS mes_inicio, SUM(t.amount) AS volumen_mes
    FROM core.transactions t
    JOIN core.accounts a USING (account_id)
    GROUP BY a.account_number, a.currency, date_trunc('month', t.tx_timestamp)
)

SELECT account_number, currency, mes_inicio, volumen_mes, 
    LAG(volumen_mes, 1) OVER (PARTITION BY account_number, currency ORDER BY mes_inicio) AS volumen_mes_anterior,
    LAG(mes_inicio, 1) OVER (PARTITION BY account_number, currency ORDER BY mes_inicio) AS mes_anterior
    FROM volumen_mensual
    ORDER BY account_number, mes_inicio;

SELECT date_trunc('month', t.tx_timestamp)::date AS mes_inicio, 
    COUNT(DISTINCT t.account_id) AS cuentas_con_movimiento,
    COUNT(*) AS total_transacciones_mes
FROM core.transactions t
GROUP BY date_trunc('month', t.tx_timestamp)
ORDER BY mes_inicio;
