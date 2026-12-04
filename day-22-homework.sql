CREATE OR REPLACE FUNCTION core.fn_account_tx_count(p_account_id uuid)
RETURNS bigint
LANGUAGE plpgsql
STABLE
AS $$
DECLARE v_tx_count bigint;
BEGIN
    SELECT COALESCE(COUNT(*), 0)
    INTO v_tx_count
    FROM core.transactions
    WHERE account_id = p_account_id;

    RETURN v_tx_count;
END;
$$;

SELECT core.fn_account_tx_count('ccccccc-cccc-cccc-cccc-cccccccccccc'::uuid) AS count_acct_3002_fn;

SELECT COUNT(*) AS count_acct_3002_directo
FROM core.transactions
WHERE account_id = 'ccccccc-cccc-cccc-cccc-cccccccccccc'::uuid;

SELECT core.fn_account_tx_count('aaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'::uuid) AS count_acct_1001_fn;

SELECT COUNT(*) AS count_acct_1001_directo
FROM core.transactions
WHERE account_id = 'aaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'::uuid;

SELECT core.fn_account_tx_count('99999999-9999-9999-9999-999999999999'::uuid) AS count_desconocido_fn;