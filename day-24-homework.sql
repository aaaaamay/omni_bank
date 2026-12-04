CREATE OR REPLACE FUNCTION core.fn_guard_transactions_immutable() RETURNS trigger 
LANGUAGE plpgsql
AS $$
BEGIN 
    RAISE EXCEPTION 'Regla de historial inmutable';
END; $$;

DROP TRIGGER IF EXISTS trg_guard_transactions_immutable ON core.transactions;

CREATE TRIGGER trg_guard_transactions_immutable
BEFORE UPDATE OR DELETE ON core.transactions 
FOR EACH ROW 
EXECUTE FUNCTION core.fn_guard_transaction_immutable();

DO $$ 
BEGIN 
    UPDATE core.transactions 
    SET amount = amount+1
    WHERE transaction_id = '10000000-0000-0000-0000-000000000001';
    EXCEPTION 
    WHEN OTHERS THEN 
    RAISE NOTICE 'UPDATE RECHAZADO';
END;
$$;

SELECT transaction_id, account_id, tx_type, amount 
FROM core.transactions 
WHERE transaction_id = '10000000-0000-0000-0000-000000000001';

DO $$
BEGIN 
    DELETE FROM core.transactions 
    WHERE transaction_id= '10000000-0000-0000-0000-000000000001';
    EXCEPTION 
    WHEN OTHERS THEN 
    RAISE EXCEPTION 'DELETE RECHAZADO';
END;
$$;

SELECT transaction_id, account_id, tx_type, amount 
FROM core.transactions 
WHERE transaction_id = '10000000-0000-0000-0000-000000000001';

SELECT event_id, event_type, payload, recorded_at 
FROM audit.universal_cdc_ledger 
WHERE source_table='core.accounts' AND event_type='BALANCE UPDATED'
ORDER BY event_id;