WITH monthly_account_volume AS (
    SELECT
        account_id,
        DATE_TRUNC('month', tx_timestamp) AS tx_month,
        SUM(amount) AS monthly_volume,
        COUNT(transaction_id) AS monthly_event_count
    FROM transactions
    GROUP BY account_id, DATE_TRUNC('month', tx_timestamp)
)
SELECT
    account_id,
    tx_month,
    monthly_volume,
    monthly_event_count,
    LAG(tx_month) OVER (PARTITION BY account_id ORDER BY tx_month) AS prev_observed_month,
    LAG(monthly_volume) OVER (PARTITION BY account_id ORDER BY tx_month) AS prev_monthly_volume,
    monthly_volume - LAG(monthly_volume) OVER (PARTITION BY account_id ORDER BY tx_month) AS volume_change
FROM monthly_account_volume
ORDER BY account_id, tx_month;
