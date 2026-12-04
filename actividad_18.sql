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
