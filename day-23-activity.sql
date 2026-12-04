CREATE OR REPLACE FUNCTION core.fn_signed_amount(p_type, core.tipo_transaccion, p_amount numeric)
RETURNS numeric 
LANGUAGE sql
IMMUTABLE 
STRICT 
AS $$
    SELECT CASE 
        WHEN p_type = 'Deposit' THEN p_amount 
        WHEN p_type IN ('WITHDRAWAL', 'TRANSFER') THEN p_amount
        ELSE p_amount 
    END;
$$;

CREATE OR REPLACE PROCEDURE core.prc_record_deposit(p_account_id uuid, p_amount numeric)
LANGUAGE plpgsql
AS $$
BEGIN 
    IF p_amount IS NULL OR p_amount <=0 THEN 
    RAISE EXCEPTION 'El importe del déposito debe ser positivo';
    END IF;

    UPDATE core.accounts 
    SET balance = balance + p_amount
    WHERE account_id = p_account_id AND is_active=TRUE;

    IF NOT FOUND THEN 
        RAISE EXCEPTION 'Cuenta no encontrada o inactiva';
    END IF;

INSERT INTO core.transactions (transaction_id, account_id, tx_type, amount, tx_timestamp, description)
VALUES (gen_random_uuid(), p_account_id, 'DEPOSIT', p_amount, clock_timestamp(), 'Depósito seguro registrado');
END;
$$;

BEGIN;

SELECT estado, balance 
FROM core.accounts
WHERE account_number = 'ACCT-1001';

SELECT estado, COUNT(*) AS total_eventos
FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

CALL core.prc_record_deposit('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',25.00);

SELECT estado, balance 
FROM core.accounts
WHERE account_number = 'ACCT-1001';

SELECT estado, COUNT(*) AS total_eventos
FROM core.transactions 
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';