CREATE INDEX IF NOT EXISTS idx_tx_withdrawal
ON core.transactions(account_id,tx_timestamp DESC)
WHERE tx_type='WITHDRAWAL' AND amount>=50;
ANALYZE core.transactions;

CREATE INDEX IF NOT EXISTS idx_omnibank_active_accounts 
ON core.accounts(customer_id) WHERE is_active=TRUE;
ANALYZE core.accounts;

SELECT transaction_id, account_id, tx_type, amount, tx_timestamp
FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa' AND tx_type='WITHDRAWAL' AND amount>=50;

SELECT account_id, account_number, customer_id, is_active 
FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active=TRUE;

EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id, account_id, tx_type, amount, tx_timestamp
FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa' AND tx_type='WITHDRAWAL' AND amount>=50;

EXPLAIN (ANALYZE, BUFFERS)
SELECT account_id, account_number, customer_id, is_active 
FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active=TRUE;