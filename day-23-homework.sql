CREATE OR REPLACE PROCEDURE core.prc_record_withdrawal(p_account_id uuid, p_amount numeric)
LANGUAGE plpgsql
AS $$
DECLARE v_current_balance numeric;
BEGIN 
    IF p_amount IS NULL OR p_amount<=0 THEN 
    RAISE EXCEPTION 'El importe del retiro debe ser positivo';
    END IF;

    SELECT balance INTO v_current_balance 
    FROM core.accounts 
    WHERE account_id = p_account_id AND is_active = TRUE
    FOR UPDATE;

    IF NOT FOUND THEN 
        RAISE EXCEPTION 'Cuenta no encontrada o inactiva';
    END IF;

    UPDATE core.accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id;

    INSERT INTO core.transactions (transaction_id, account_id, tx_type, amount, tx_timestamp, description)
    VALUES (gen_random_uuid(), p_account_id, 'WITHDRWAL', p_amount, clock_timestamp, 'Retiro seguro registrado');
    END;
    $$;

BEGIN;
SELECT balance AS saldo_anterior 
FROM core.accounts 
WHERE account_number='ACCT-1001';

CALL core.prc_record_withdrawal('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 100000);

ROLLBACK;

BEGIN;

SELECT 'Antes del retiro' AS estado, balance 
FROM core.accounts 
WHERE account_number = 'ACCT-1001';

SELECT 'Conteo de movimiento previo' AS estado, COUNT(*) AS total_eventos
FROM core.transactions 
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

CALL core.prc_record_withdrawal('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 25);

SELECT 'Dentro de la transaccion' AS estado, balance 
FROM core.accounts 
WHERE account_number='ACCT-1001';

SELECT * FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
ORDER BY tx_timestamp DESC LIMIT 1;

ROLLBACK;

SELECT 'Estado final' AS estado, balance 
FROM core.accounts 
WHERE account_number='ACCT-1001';

SELECT 'Conteo final' AS estado, COUNT(*) AS total_eventos
FROM core.transactions 
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';