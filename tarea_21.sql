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

fix:
SELECT indexname FROM pg_indexes
WHERE schemaname='analytics' AND tablename='mv_monthly_account_volume'
  AND indexname='uq_mv_monthly_account_volume';
REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;
SELECT month,COUNT(*) AS account_month_groups,
       SUM(tx_count) AS transaction_count,SUM(gross_volume) AS gross_volume
FROM analytics.mv_monthly_account_volume
GROUP BY month ORDER BY month;
SELECT date_trunc('month',tx_timestamp)::date AS month,
       COUNT(*) AS transaction_count,SUM(amount) AS gross_volume
FROM core.transactions GROUP BY 1 ORDER BY 1;
SELECT COUNT(*) AS account_count FROM analytics.vw_customer_activity;

lo que aprendi:
Aprendí a verificar el estado y los índices de una vista materializada en el catálogo del sistema (pg_matviews y pg_indexes), refrescarla de forma concurrente y cotejar sus totales contra la tabla base y la vista de actividad.
