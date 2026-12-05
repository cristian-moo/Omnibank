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

fix:
SELECT transaction_id,amount,tx_type,tx_timestamp FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp>=TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id,amount,tx_type,tx_timestamp FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp>=TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;
EXPLAIN (ANALYZE, BUFFERS)
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
CREATE INDEX IF NOT EXISTS idx_tx_account_time
ON core.transactions(account_id,tx_timestamp DESC) INCLUDE (amount,tx_type);
CREATE INDEX IF NOT EXISTS idx_accounts_active_customer
ON core.accounts(customer_id) WHERE is_active;
ANALYZE core.transactions;
ANALYZE core.accounts;
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id,amount,tx_type,tx_timestamp FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp>=TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;
EXPLAIN (ANALYZE, BUFFERS)
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;

lo que aprendi:
Aprendí a crear índices compuestos y parciales (CREATE INDEX con WHERE y DESC), a consultar los índices existentes en pg_indexes y a analizar el rendimiento y uso de buffers de mis consultas con EXPLAIN (ANALYZE, BUFFERS).
