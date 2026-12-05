SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'audit'
  AND table_name = 'universal_cdc_ledger'
ORDER BY ordinal_position;

SELECT
    event_type,
    payload,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED';

CREATE INDEX IF NOT EXISTS idx_ledger_payload_gin
ON audit.universal_cdc_ledger
USING GIN (payload);

CREATE INDEX IF NOT EXISTS idx_ledger_recorded_at_brin
ON audit.universal_cdc_ledger
USING BRIN (recorded_at);

CREATE TABLE IF NOT EXISTS audit.review_windows (
    window_id BIGSERIAL PRIMARY KEY,
    review_period TSTZRANGE NOT NULL
);

INSERT INTO audit.review_windows (review_period)
SELECT tstzrange('[2026-09-01 00:00+00, 2026-10-01 00:00+00)')
WHERE NOT EXISTS (
    SELECT 1 FROM audit.review_windows
);

CREATE INDEX IF NOT EXISTS idx_review_windows_gist
ON audit.review_windows
USING GiST (review_period);

SELECT
    event_type,
    payload,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED'
  AND payload ? 'new_balance';

SELECT
    event_type,
    recorded_at,
    payload
FROM audit.universal_cdc_ledger
WHERE recorded_at >= (
    SELECT MIN(recorded_at)
    FROM audit.universal_cdc_ledger
    WHERE event_type = 'BALANCE_UPDATED'
)
AND recorded_at <= (
    SELECT MAX(recorded_at)
    FROM audit.universal_cdc_ledger
    WHERE event_type = 'BALANCE_UPDATED'
);

SELECT
    window_id,
    review_period,
    review_period @> TIMESTAMPTZ '2026-09-15 00:00+00' AS pertenece_septiembre
FROM audit.review_windows;

SELECT
    window_id,
    review_period
FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-10-01 00:00+00';

CREATE INDEX IF NOT EXISTS idx_transactions_description_gin
ON core.transaction
USING GIN (to_tsvector('spanish', description));

SELECT
    description,
    to_tsvector('spanish', description) AS vector_texto
FROM core.transactions
WHERE to_tsvector('spanish', description) @@ plainto_tsquery('spanish', 'transferencia');

fix:
CREATE INDEX IF NOT EXISTS idx_cdc_payload_gin
ON audit.universal_cdc_ledger USING gin(payload);
CREATE INDEX IF NOT EXISTS idx_cdc_recorded_brin
ON audit.universal_cdc_ledger USING brin(recorded_at);
CREATE INDEX IF NOT EXISTS idx_tx_description_fts
ON core.transactions USING gin(to_tsvector('spanish',coalesce(description,'')));
CREATE TABLE IF NOT EXISTS audit.review_windows (
 window_id bigserial PRIMARY KEY, review_period tstzrange NOT NULL
);
INSERT INTO audit.review_windows(review_period)
SELECT tstzrange('2026-09-01 00:00+00','2026-10-01 00:00+00','[)')
WHERE NOT EXISTS (SELECT 1 FROM audit.review_windows);
CREATE INDEX IF NOT EXISTS idx_review_windows_gist
ON audit.review_windows USING gist(review_period);
SELECT event_id FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'new_balance';
SELECT event_id,recorded_at FROM audit.universal_cdc_ledger
WHERE recorded_at>=TIMESTAMPTZ '2000-01-01 00:00+00';
SELECT window_id FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';
SELECT transaction_id FROM core.transactions
WHERE to_tsvector('spanish',coalesce(description,'')) @@ plainto_tsquery('spanish','Abono');
EXPLAIN SELECT event_id FROM audit.universal_cdc_ledger
WHERE payload ? 'new_balance';
EXPLAIN SELECT event_id FROM audit.universal_cdc_ledger
WHERE recorded_at>=TIMESTAMPTZ '2000-01-01 00:00+00';
EXPLAIN SELECT transaction_id FROM core.transactions
WHERE to_tsvector('spanish',coalesce(description,'')) @@ plainto_tsquery('spanish','Abono');
EXPLAIN SELECT window_id FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';
REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;
SELECT (SELECT COUNT(*) FROM core.transactions) AS source_count,
       (SELECT COALESCE(SUM(tx_count),0) FROM analytics.mv_monthly_account_volume) AS materialized_count,
       (SELECT COALESCE(SUM(amount),0) FROM core.transactions) AS source_gross_volume,
       (SELECT COALESCE(SUM(gross_volume),0) FROM analytics.mv_monthly_account_volume) AS materialized_gross_volume;

lo que aprendi:
Aprendí a crear índices especializados en PostgreSQL (GIN para JSONB y búsqueda de texto completo con to_tsvector / plainto_tsquery, BRIN para marcas de tiempo y GiST para rangos TSTZRANGE), así como a consultar rangos con el operador @> y existencia de claves JSONB con ?.