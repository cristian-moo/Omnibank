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

fix:
WITH monthly AS (
 SELECT account_id, date_trunc('month',tx_timestamp)::date AS month, SUM(amount) AS gross_volume
 FROM core.transactions GROUP BY account_id, date_trunc('month',tx_timestamp)::date
), compared AS (
 SELECT *, LAG(month) OVER w AS previous_month,
           LAG(gross_volume) OVER w AS previous_volume
 FROM monthly WINDOW w AS (PARTITION BY account_id ORDER BY month)
)
SELECT account_id, month, gross_volume, previous_month, previous_volume,
       gross_volume - previous_volume AS observed_month_delta,
       (previous_month = (month - INTERVAL '1 month')::date) AS consecutive_month
FROM compared ORDER BY account_id, month;
SELECT date_trunc('month',tx_timestamp)::date AS month,
       COUNT(*) AS event_count,COUNT(DISTINCT account_id) AS account_month_groups
FROM core.transactions GROUP BY 1 ORDER BY 1;

lo que aprendi:

Aprendí a preparar resúmenes mensuales por cuenta con una CTE (DATE_TRUNC y agregaciones) para luego analizar cambios respecto al mes previo y variaciones de volumen con LAG.
