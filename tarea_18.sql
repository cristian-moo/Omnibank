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
