CREATE OR REPLACE FUNCTION core.fn_customer_gross(
    p_customer_id uuid
)
RETURNS numeric
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_gross_volume numeric;
BEGIN
    SELECT COALESCE(SUM(t.amount), 0)
    INTO v_gross_volume
    FROM core.accounts a
    JOIN core.transaction t
        ON t.account_id = a.account_id
    WHERE a.customer_id = p_customer_id;

    RETURN COALESCE(v_gross_volume, 0);
END;
$$;

SELECT core.fn_customer_gross(customer_id)
FROM core.customer
WHERE first_name = 'John';

SELECT core.fn_customer_gross(customer_id)
FROM core.customer
WHERE first_name = 'Humberto';

SELECT
    c.first_name,
    COALESCE(SUM(t.amount), 0) AS gross_volume
FROM core.customer c
LEFT JOIN core.accounts a
    ON a.customer_id = c.customer_id
LEFT JOIN core.transactions t
    ON t.account_id = a.account_id
WHERE c.first_name IN ('John', 'Humberto')
GROUP BY c.customer_id, c.first_name
ORDER BY c.first_name;

SELECT
    n.nspname AS schema_name,
    p.proname AS function_name,
    p.provolatile AS volatility
FROM pg_proc p
JOIN pg_namespace n
    ON n.oid = p.pronamespace
WHERE n.nspname = 'core'
  AND p.proname = 'fn_customer_gross';
