SELECT COUNT(*) AS total_eventos FROM core.transactions;

INSERT INTO core.transactions (transaction_id, account_id, tx_type, amount, tx_timestamp, description)
VALUES ('10000000-0000-0000-0000-000000000005', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'WITHDRAWAL', 75, '2026-10-01 10:00+00', 'Retiro histórico de octubre'),
       ('10000000-0000-0000-0000-000000000006' 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'DEPOSIT', 125, '2026-10-02 10:00+00', 'Depósito histórico de octubre')
ON CONFLICT (transaction_id) DO NOTHING;

SELECT COUNT(*) AS total_eventos FROM core.transactions;

WITH Volumen_cuentas AS (
    SELECT a.account_id, a.account_number, a.currency, a.is_active, COALESCE(SUM(t.amount), 0) AS volumen_total
    FROM core.accounts a 
    LEFT JOIN core.transactions t ON t.account_id = a.account_id
    WHERE a.is_active 
    GROUP BY a.account_id, a.account_number, a.currency, a.is_active
)

SELECT account_number, currency, volumen_total,
    DENSE_RANK() OVER (ORDER BY volumen_total DESC) AS volumen_rank,
    NTILE(3) OVER (ORDER BY volumen_total DESC, account_number) AS tercil_volumen
    FROM Volumen_cuentas
    ORDER BY volumen_rank, account_number;

SELECT t.transaction_id, a.account_number, t.tx_timestamp, t.amount, 
    LAG(t.amount, 1) OVER (PARTITION BY t.account_id ORDER BY t.tx_timestamp, t.transaction_id) AS monto_anterior,
    LEAD(t.amount, 1) OVER (PARTITION BY t.account_id ORDER BY t.tx_timestamp, t.transaction_id) AS monto_siguiente
    FROM core.transactions t 
    JOIN core.accounts a USING (account_id)
    ORDER BY a.account_number, t.tx_timestamp, t.transaction_id;