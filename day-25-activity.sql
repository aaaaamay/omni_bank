SELECT account_id, tx_timestamp
FROM core.transactions 
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'   AND tx_timestamp>=TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;

EXPLAIN(ANALYZE, BUFFERS)
SELECT account_id, tx_timestamp
FROM core.transactions 
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'   AND tx_timestamp>=TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;

SELECT account_id, account_number, customer_id 
FROM core.accounts 
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active = TRUE;

EXPLAIN(ANALYZE, BUFFERS)
SELECT account_id, account_number, customer_id 
FROM core.accounts 
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active = TRUE;

CREATE INDEX IF NOT EXISTS idx_omnibank_transactions
ON core.transactions(account_id, tx_timestamp DESC) INCLUDE (tx_type, amount);
ANALYZE core.transactions;
EXPLAIN(ANALYZE, BUFFERS)
SELECT account_id, tx_timestamp
FROM core.transactions 
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'   AND tx_timestamp>=TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;

CREATE INDEX IF NOT EXISTS idx_omnibank_accounts_john
ON core.accounts(customer_id) WHERE is_active = TRUE;
ANALYZE core.accounts 
EXPLAIN(ANALYZE, BUFFERS)
SELECT account_id, account_number, customer_id 
FROM core.accounts 
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active = TRUE;
