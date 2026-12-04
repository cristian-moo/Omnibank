SELECT version();

SELECT *
FROM transactions
WHERE account_id = 'ACCT-1001'
  AND tx_timestamp >= TIMESTAMP '2026-09-01 00:00:00'
ORDER BY tx_timestamp DESC;

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM transactions
WHERE account_id = 'ACCT-1001'
  AND tx_timestamp >= TIMESTAMP '2026-04-01 00:00:00'
ORDER BY tx_timestamp DESC;

SELECT *
FROM accounts
WHERE customer_id = (
    SELECT customer_id
    FROM customers
    WHERE first_name = 'John'
)
AND is_active = TRUE;

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM accounts
WHERE customer_id = (
    SELECT customer_id
    FROM customers
    WHERE first_name = 'John'
)
AND is_active = TRUE;

CREATE INDEX idx_transactions_account_timestamp
ON transaction (account_id, tx_timestamp DESC);

CREATE INDEX idx_accounts_active_customer
ON accounts (customer_id)
WHERE is_active = TRUE;

SELECT *
FROM transactions
WHERE account_id = 'ACCT-1001'
  AND tx_timestamp >= TIMESTAMP '2026-09-01 00:00:00'
ORDER BY tx_timestamp DESC;

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM transactions
WHERE account_id = 'ACCT-1001'
  AND tx_timestamp >= TIMESTAMP '2026-04-01 00:00:00'
ORDER BY tx_timestamp DESC;

SELECT *
FROM accounts
WHERE customer_id = (
    SELECT customer_id
    FROM customers
    WHERE first_name = 'John'
)
AND is_active = TRUE;

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM accounts
WHERE customer_id = (
    SELECT customer_id
    FROM customers
    WHERE first_name = 'John'
)
AND is_active = TRUE;

SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename IN ('transactions', 'accounts')
ORDER BY tablename, indexname;
