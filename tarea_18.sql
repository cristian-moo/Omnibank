SELECT
    SUM(balance) AS saldo_activo_directo
FROM accounts
WHERE is_active = 1;

SELECT
    currency,
    account_type,
    SUM(balance) AS saldo_activo,
    GROUPING(currency) AS grp_currency,
    GROUPING(account_type) AS grp_account_type
FROM accounts
WHERE is_active = 1
GROUP BY CUBE (currency, account_type)
ORDER BY
    GROUPING(currency),
    GROUPING(account_type),
    currency,
    account_type;

fix:
SELECT GROUPING(currency,account_type) AS subtotal_level,
       currency, account_type, COUNT(*) AS account_count, SUM(balance) AS balance_total
FROM core.accounts WHERE is_active
GROUP BY CUBE(currency,account_type)
ORDER BY subtotal_level,currency,account_type;
SELECT SUM(balance) AS direct_total FROM core.accounts WHERE is_active;

lo que aprendi:Aprendí a obtener un saldo activo directo y contrastarlo con agregaciones multidimensionales usando GROUP BY CUBE, identificando qué columnas se agrupan mediante GROUPING.
