SELECT
    event_id,
    record_id,
    event_type,
    payload->>'new_balance' AS new_balance,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED'
  AND payload ? 'new_balance';

EXPLAIN
SELECT
    event_id,
    record_id,
    event_type,
    payload->>'new_balance' AS new_balance,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED'
  AND payload ? 'new_balance';

SELECT
    event_id,
    record_id,
    event_type,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE recorded_at IS NOT NULL
ORDER BY recorded_at;

EXPLAIN
SELECT
    event_id,
    record_id,
    event_type,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE recorded_at IS NOT NULL
ORDER BY recorded_at;

SELECT
    window_id,
    review_period
FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';

REFRESH MATERIALIZED VIEW
analytics.mv_monthly_account_volume;

SELECT *
FROM analytics.mv_monthly_account_volume;

SELECT
    COUNT(*) AS total_movimientos,
    SUM(amount) AS volumen_bruto
FROM core.transactions;

SELECT
    SUM(tx_count) AS total_movimientos,
    SUM(volume) AS volumen_bruto
FROM analytics.mv_monthly_account_volume;

fix:
ANALYZE audit.universal_cdc_ledger;
ANALYZE core.transactions;
SELECT event_id,record_id,recorded_at,payload->>'new_balance' AS new_balance
FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'new_balance';
EXPLAIN (ANALYZE, BUFFERS)
SELECT event_id FROM audit.universal_cdc_ledger WHERE payload ? 'new_balance';
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id FROM core.transactions
WHERE to_tsvector('spanish',coalesce(description,'')) @@ plainto_tsquery('spanish','Abono');
REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;
SELECT (SELECT COUNT(*) FROM core.transactions) AS base_count,
       (SELECT COALESCE(SUM(tx_count),0) FROM analytics.mv_monthly_account_volume) AS materialized_count,
       (SELECT COALESCE(SUM(amount),0) FROM core.transactions) AS base_volume,
       (SELECT COALESCE(SUM(gross_volume),0) FROM analytics.mv_monthly_account_volume) AS materialized_volume;

lo que aprendi: Aprendí a consultar eventos de auditoría filtrando claves JSONB y rangos de tiempo con @>, comparar planes con EXPLAIN, refrescar la vista materializada y contrastar el volumen total entre core.transactions y mv_monthly_account_volume.