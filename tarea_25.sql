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

fix:

CREATE INDEX IF NOT EXISTS idx_tx_withdrawal_50
ON core.transactions(account_id,tx_timestamp DESC)
WHERE tx_type='WITHDRAWAL' AND amount>=50;
CREATE INDEX IF NOT EXISTS idx_accounts_active_customer
ON core.accounts(customer_id) WHERE is_active;
SELECT transaction_id,amount FROM core.transactions
WHERE tx_type='WITHDRAWAL' AND amount>=50
  AND account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id,amount FROM core.transactions
WHERE tx_type='WITHDRAWAL' AND amount>=50
  AND account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
EXPLAIN (ANALYZE, BUFFERS)
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;

lo que aprendi:
Aprendí a crear índices parciales filtrados por tipo de operación, monto y estado activo, consultar sus definiciones en pg_indexes y revisar los planes de ejecución con EXPLAIN (ANALYZE, BUFFERS).