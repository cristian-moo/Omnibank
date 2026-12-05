CREATE OR REPLACE FUNCTION core.fn_account_tx_count(
    p_account_id uuid
)
RETURNS bigint
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_tx_count bigint;
BEGIN
    SELECT COUNT(*)
    INTO v_tx_count
    FROM core.transactions
    WHERE account_id = p_account_id;

    RETURN v_tx_count;
END;
$$;

SELECT
    account_number,
    core.fn_account_tx_count(account_id) AS total_eventos
FROM core.accounts
WHERE account_number = 'ACCT-3002';

SELECT
    account_number,
    core.fn_account_tx_count(account_id) AS total_eventos
FROM core.accounts
WHERE account_number = 'ACCT-1001';

SELECT
    a.account_number,
    core.fn_account_tx_count(a.account_id) AS resultado_funcion,
    COUNT(t.account_id) AS resultado_directo
FROM core.accounts a
LEFT JOIN core.transactions t
    ON t.account_id = a.account_id
WHERE a.account_number IN ('ACCT-3002', 'ACCT-1001')
GROUP BY a.account_id, a.account_number
ORDER BY a.account_number;

SELECT core.fn_account_tx_count(
    '00000000-0000-0000-0000-000000000000'::uuid
) AS total_eventos;

fix:

CREATE OR REPLACE FUNCTION core.fn_account_tx_count(p_account_id uuid)
RETURNS bigint LANGUAGE plpgsql STABLE AS $$
DECLARE v_count bigint;
BEGIN
 SELECT COUNT(*) INTO v_count FROM core.transactions WHERE account_id=p_account_id;
 RETURN v_count;
END; $$;
SELECT core.fn_account_tx_count('dddddddd-dddd-dddd-dddd-dddddddddddd');
SELECT a.account_number,core.fn_account_tx_count(a.account_id) AS function_count,
       (SELECT COUNT(*) FROM core.transactions t WHERE t.account_id=a.account_id) AS direct_count
FROM core.accounts a WHERE a.account_number IN ('ACCT-3002','ACCT-1001')
ORDER BY a.account_number;

lo que aprendi:
Aprendí a encapsular el conteo de movimientos por cuenta en una función STABLE (core.fn_account_tx_count), validar su salida comparándola con un LEFT JOIN y probar casos sin coincidencias usando un UUID nulo.