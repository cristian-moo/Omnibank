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

fix:

CREATE OR REPLACE FUNCTION core.fn_customer_gross(p_customer_id uuid)
RETURNS numeric LANGUAGE plpgsql STABLE AS $$
DECLARE v_total numeric;
BEGIN
 SELECT COALESCE(SUM(t.amount),0) INTO v_total
 FROM core.accounts a LEFT JOIN core.transactions t USING (account_id)
 WHERE a.customer_id=p_customer_id;
 RETURN v_total;
END; $$;
SELECT core.fn_customer_gross('11111111-1111-1111-1111-111111111111');
SELECT c.email,core.fn_customer_gross(c.customer_id) AS function_volume,
       COALESCE(SUM(t.amount),0) AS direct_volume
FROM core.customers c LEFT JOIN core.accounts a USING (customer_id)
LEFT JOIN core.transactions t USING (account_id)
WHERE c.email IN ('john.doe@email.com','hlopez@email.com')
GROUP BY c.customer_id,c.email ORDER BY c.email;

lo que aprendi:Aprendí a crear una función en PL/pgSQL (core.fn_customer_gross) que recibe un uuid y devuelve el volumen bruto acumulado de un cliente con COALESCE, a probarla en consultas SELECT y a inspeccionar sus metadatos en pg_proc y pg_namespace.