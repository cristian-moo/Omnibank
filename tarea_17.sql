SELECT
    account_id,
    transaction_id,
    tx_timestamp,
    amount,
    SUM(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS accumulated_rows,
    SUM(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS accumulated_range
FROM core.transactions
ORDER BY
    account_id,
    tx_timestamp,
    transaction_id;

WITH diagnostic_events (event_id, tx_timestamp, amount) AS (
    VALUES
        (1, TIMESTAMP '2026-01-01 10:00:00', 10),
        (2, TIMESTAMP '2026-01-01 10:00:00', 20),
        (3, TIMESTAMP '2026-01-01 10:00:00', 30)
)
SELECT
    event_id,
    tx_timestamp,
    amount,
    SUM(amount) OVER (
        ORDER BY tx_timestamp, event_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS accumulated_rows,
    SUM(amount) OVER (
        ORDER BY tx_timestamp
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS accumulated_range
FROM diagnostic_events
ORDER BY
    tx_timestamp,
    event_id;
