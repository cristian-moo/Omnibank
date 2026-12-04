SELECT
    schemaname,
    matviewname,
    ispopulated
FROM pg_matviews
WHERE schemaname = 'analytics'
  AND matviewname = 'mv_monthly_account_volume';

SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'analytics'
  AND tablename = 'mv_monthly_account_volume';

REFRESH MATERIALIZED VIEW CONCURRENTLY
analytics.mv_monthly_account_volume;

SELECT
    month,
    SUM(tx_count) AS total_eventos,
    SUM(gross_volume) AS volumen_total
FROM analytics.mv_monthly_account_volume
GROUP BY month
ORDER BY month;

SELECT
    DATE_TRUNC('month', tx_timestamp)::date AS month,
    COUNT(*) AS total_eventos,
    SUM(amount) AS volumen_total
FROM core.transactions
GROUP BY DATE_TRUNC('month', tx_timestamp)::date
ORDER BY month;

SELECT COUNT(*) AS total_cuentas
FROM analytics.vw_customer_activity;
