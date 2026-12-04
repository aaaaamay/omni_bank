CREATE SCHEMA IF NOT EXISTS audit;

CREATE TABLE IF NOT EXISTS audit.universal_cdc_ledger(
    event_id bigserial PRIMARY KEY, 
    source_table text NOT NULL,
    event_type text NOT NULL, 
    record_id UUID NOT NULL,
    payload jsonb NOT NULL, 
    recorded_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

SELECT account_id, account_number, balance
FROM core.accounts 
WHERE account_number = 'ACCT-3001';

SELECT COUNT(*) AS eventos_previos_acct_3001
FROM audit.universal_cdc_ledger a
JOIN core.accounts c ON a.record_id = c.account_id
WHERE c.account_number ='ACCT-3001' AND a.event_type='BALANCE UPDATED';

CREATE OR REPLACE FUNCTION core.fn_audit_account_balance()
RETURNS trigger 
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.balance IS DISTINCT FROM OLD.balance THEN 
    INSERT INTO audit.universal_cdc_ledger (source_table, event_type, record_id, payload)
    VALUES ('core.accounts', 'BALANCE UPDATED', NEW.account_id, Jsonb_build_object (
        'old_balance', OLD.balance,
        'new_balance', NEW.balance
    ));
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_core_accounts_balance_cdc ON core.accounts;

CREATE TRIGGER trg_core_accounts_balance_cdc
AFTER UPDATE OF balance ON core.accounts 
FOR EACH ROW 
WHEN (OLD.balance IS DISTINCT FROM NEW.balance)
EXECUTE FUNCTION core.fn_audit_account_balance();

UPDATE core.accounts 
SET balance = 1
WHERE account_number='ACCT-3001';

SELECT event_id, source_table, event_type, record_id, payload, recorded_at
FROM audit.universal_cdc_ledger a 
JOIN core.accounts c ON a.record_id = c.account_id
WHERE c.account_number = 'ACCT-3001' AND a.event_type='BALANCE UPDATED'
ORDER BY a.event_id;