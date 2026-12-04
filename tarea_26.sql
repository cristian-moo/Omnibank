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
