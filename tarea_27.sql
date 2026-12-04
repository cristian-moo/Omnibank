DROP POLICY IF EXISTS accounts_update_policy ON core.accounts;

CREATE POLICY accounts_update_policy
ON core.accounts
FOR UPDATE
TO omnibank_app
USING (
    customer_id = NULLIF(current_setting('omnibank.customer_id', true), '')::uuid
)
WITH CHECK (
    customer_id = NULLIF(current_setting('omnibank.customer_id', true), '')::uuid
);

GRANT UPDATE (balance) ON core.accounts TO omnibank_app;
GRANT omnibank_app TO CURRENT_USER;

SELECT account_number, balance
FROM core.accounts
WHERE account_number = 'ACCT-1001';

BEGIN;
SET LOCAL ROLE omnibank_app;
SELECT set_config(
    'omnibank.customer_id',
    '11111111-1111-1111-1111-111111111111',
    true
);

SELECT account_number, customer_id
FROM core.accounts
ORDER BY account_number;

SELECT COUNT(*) AS cuentas_visibles_de_john
FROM core.accounts;

UPDATE core.accounts
SET balance = balance + 1
WHERE account_number = 'ACCT-1001'
RETURNING account_number, balance;

UPDATE core.accounts
SET balance = balance + 1
WHERE account_number = 'ACCT-2001'
RETURNING account_number, balance;

SELECT account_number, customer_id
FROM core.accounts
WHERE account_number = 'ACCT-2001';

ROLLBACK;

SELECT account_number, balance
FROM core.accounts
WHERE account_number = 'ACCT-1001';
