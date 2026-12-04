CREATE OR REPLACE FUNCTION core.fn_customer_gross (p_customer_id uuid)
RETURNS numeric 
LANGUAGE plpgsql
STABLE 
AS $$ 
DECLARE v_total_gross numeric;
BEGIN
    SELECT COALESCE(SUM(t.amount), 0) 
    INTO v_total_gross
    FROM core.transactions t 
    JOIN core.accounts a USING (account_id)
    WHERE a.customer_id = p_customer_id;

    RETURN v_total_gross;
END;
$$;

SELECT core.fn_customer_gross('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa') AS volumen_john_fn;

SELECT SUM(t.amount) AS volumen_john_directo
FROM core.accounts a 
JOIN core.transactions t USING (account_id)
WHERE a.customer_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

SELECT core.fn_customer_gross('00000000-0000-0000-0000-000000000000') AS volumen_inexistente_fn;

SELECT COALESCE(SUM(t.amount), 0) AS volumen_inexistente_directo
FROM core.accounts a
LEFT JOIN core.transactions t USING (account_id)
WHERE a.customer_id = '00000000-0000-0000-0000-000000000000';