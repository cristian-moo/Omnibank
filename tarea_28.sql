CREATE SCHEMA IF NOT EXISTS analytics;

DROP MATERIALIZED VIEW IF EXISTS analytics.mv_customer_flow;

CREATE MATERIALIZED VIEW analytics.mv_customer_flow AS
WITH account_metrics AS (
    SELECT
        a.account_id,
        a.customer_id,
        COUNT(t.transaction_id) AS movement_count,
        COALESCE(SUM(t.amount), 0::numeric) AS gross_volume,
        COALESCE(
            SUM(
                core.fn_signed_amount(
                    t.tx_type,
                    t.amount
                )
            ),
            0::numeric
        ) AS net_recorded_flow
