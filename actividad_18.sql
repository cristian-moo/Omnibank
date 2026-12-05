SELECT
    SUM(balance) AS total_balance_activo
FROM accounts
WHERE is_active = 1;

SELECT
    CASE
        WHEN GROUPING(currency, account_type) = 3 THEN 'Total general'
        WHEN GROUPING(account_type) = 1 THEN 'Subtotal por moneda'
        WHEN GROUPING(currency) = 1 THEN 'Subtotal por tipo de cuenta'
        ELSE 'DETALLE'
    END AS nivel,
    currency,
    account_type,
    SUM(balance) AS saldo_activo
FROM accounts
WHERE is_active = 1
GROUP BY ROLLUP (currency, account_type)
ORDER BY
    GROUPING(currency, account_type),
    currency,
    account_type;

SELECT
    CASE
        WHEN GROUPING(currency, account_type) = 3 THEN 'Total general'
        WHEN GROUPING(account_type) = 1 THEN 'Subtotal por moneda'
        WHEN GROUPING(currency) = 1 THEN 'Subtotal por tipo de cuenta'
        ELSE 'DETALLE'
    END AS nivel,
    currency,
    account_type,
    SUM(balance) AS saldo_activo
FROM accounts
WHERE is_active = 1
GROUP BY GROUPING SETS (
    (currency, account_type),
    (currency),
    ()
)
ORDER BY
    GROUPING(currency, account_type),
    currency,
    account_type;

fix:
SELECT CASE WHEN GROUPING(currency)=1 THEN 'TODAS' ELSE currency::text END AS currency,
       CASE WHEN GROUPING(account_type)=1 THEN 'TODOS' ELSE account_type::text END AS account_type,
       GROUPING(currency,account_type) AS subtotal_level, SUM(balance) AS balance_total
FROM core.accounts WHERE is_active
GROUP BY ROLLUP(currency,account_type) ORDER BY GROUPING(currency,account_type),currency,account_type;

SELECT CASE WHEN GROUPING(currency)=1 THEN 'TODAS' ELSE currency::text END AS currency,
       CASE WHEN GROUPING(account_type)=1 THEN 'TODOS' ELSE account_type::text END AS account_type,
       GROUPING(currency,account_type) AS subtotal_level,SUM(balance) AS balance_total
FROM core.accounts WHERE is_active
GROUP BY GROUPING SETS ((currency,account_type),(currency),())
ORDER BY GROUPING(currency,account_type),currency,account_type;
SELECT SUM(balance) AS direct_total FROM core.accounts WHERE is_active;

lo que aprendi:Aprendí a generar subtotales jerárquicos y un total general con GROUP BY ROLLUP, clasificando cada nivel de agregación con GROUPING(...) y una expresión CASE para reportar saldos de cuentas activas.
