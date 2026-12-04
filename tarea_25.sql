CREATE INDEX IF NOT EXISTS idx_transactions_withdrawal
ON core.transactions (amount)
WHERE tx_type = 'WITHDRAWAL'
  AND amount >= 50;

SELECT
    c.first_name,
    t.transaction_id,
    t.tx_type,
    t.amount,
    t.tx_timestamp
FROM core.transactions t
JOIN core.accounts a
    ON t.account_id = a.account_id
JOIN core.customers c
    ON a.customer_id = c.customer_id
WHERE t.tx_type = 'WITHDRAWAL'
  AND t.amount >= 50
  AND c.first_name = 'John'
ORDER BY t.tx_timestamp;

CREATE INDEX IF NOT EXISTS idx_accounts_active
ON core.accounts (customer_id, account_number)
WHERE is_active = TRUE;

SELECT
    account_id,
    customer_id,
    account_number,
    is_active,
    balance
FROM core.accounts
WHERE account_number = 'ACCT-1001'
  AND is_active = TRUE;

EXPLAIN (ANALYZE, BUFFERS)
SELECT
    account_id,
    customer_id,
    account_number,
    is_active,
    balance
FROM core.accounts
WHERE account_number = 'ACCT-1001'
  AND is_active = TRUE;

SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'core'
  AND indexname IN (
      'idx_transactions_withdrawal',
      'idx_accounts_active'
  );
