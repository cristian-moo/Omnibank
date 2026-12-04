SELECT
    t.account_id,
    a.currency,
    t.tx_timestamp,
    t.transaction_id,
    t.amount,
    AVG(t.amount) OVER (
        PARTITION BY t.account_id
    ) AS account_avg_amount,
    AVG(t.amount) OVER (
        PARTITION BY a.currency
    ) AS currency_avg_amount,
    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp, t.transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_volume
FROM transactions t
INNER JOIN accounts a ON t.account_id = a.account_id
ORDER BY t.account_id, t.tx_timestamp, t.transaction_id;
