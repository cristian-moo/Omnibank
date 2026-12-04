INSERT INTO transactions (
    transaction_id, account_id, tx_type, amount,
    tx_timestamp, description
)
VALUES
    (
        '10000000-0000-0000-0000-000000000005',
        '99999999-9999-9999-9999-999999999999',
        'WITHDRAWAL', 75, '2026-10-01 10:00:00+00',
        'Retiro historico'
    ),
    (
        '10000000-0000-0000-0000-000000000006',
        '66666666-6666-6666-6666-666666666666',
        'DEPOSIT', 125, '2026-10-02 10:00:00+00',
        'Deposito historico'
    )
ON CONFLICT (transaction_id) DO NOTHING;

SELECT
    account_id,
    tx_timestamp,
    amount,
    LAG(amount) OVER (PARTITION BY account_id ORDER BY tx_timestamp, transaction_id) AS prev_amount,
    LEAD(amount) OVER (PARTITION BY account_id ORDER BY tx_timestamp, transaction_id) AS next_amount
FROM transactions
ORDER BY account_id, tx_timestamp, transaction_id;
