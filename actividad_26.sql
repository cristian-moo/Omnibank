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
