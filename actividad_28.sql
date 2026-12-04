CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE VIEW analytics.vw_account_recorded_flow AS
SELECT
    t.transaction_id,
    t.account_id,
    t.tx_type,
    t.amount,
    t.tx_timestamp,
    core.fn_signed_amount(t.tx_type, t.amount) AS signed_flow,
    COUNT(*) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp
        RANGE BETWEEN INTERVAL '72 hours' PRECEDING AND CURRENT ROW
    ) AS event_in_72h
FROM core.transactions AS t;
