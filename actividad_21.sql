CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE VIEW analytics.vw_customer_activity AS
SELECT
    a.account_id,
    a.account_number,
    a.is_active,
    COALESCE(tx_count, 0) AS tx_count,
    COALESCE(t.gross_volume, 0) AS gross_volume
FROM core.accounts a
LEFT JOIN (
    SELECT
        account_id,
        COUNT(*) AS tx_count,
        SUM(amount) AS gross_volume
    FROM core.transactions
    GROUP BY account_id
) t ON a.account_id = t.account_id;

CREATE MATERIALIZED VIEW analytics.mv_monthly_account_volume AS
SELECT
    account_id,
    DATE_TRUNC('month', tx_timestamp)::date AS month,
    COUNT(*) AS tx_count,
    SUM(amount) AS gross_volume
FROM core.transactions
GROUP BY
    account_id,
    DATE_TRUNC('month', tx_timestamp)::date;

CREATE UNIQUE INDEX ux_monthly_account_volume
ON analytics.mv_monthly_account_volume (account_id, month);

SELECT *
FROM analytics.vw_customer_activity
ORDER BY account_id;

SELECT *
FROM analytics.mv_monthly_account_volume
ORDER BY account_id, month;

SELECT
    COUNT(*) AS total_grupos,
    SUM(tx_count) AS total_movimientos,
    SUM(gross_volume) AS volumen_total
FROM analytics.mv_monthly_account_volume;

SELECT account_number, tx_count
FROM analytics.vw_customer_activity
WHERE tx_count = 0;

REFRESH MATERIALIZED VIEW CONCURRENTLY
analytics.mv_monthly_account_volume;


fix:CREATE SCHEMA IF NOT EXISTS analytics;
CREATE OR REPLACE VIEW analytics.vw_customer_activity AS
SELECT a.account_id,a.account_number,c.email,COUNT(t.transaction_id) AS tx_count,
       COALESCE(SUM(t.amount),0) AS gross_volume
FROM core.accounts a JOIN core.customers c USING (customer_id)
LEFT JOIN core.transactions t USING (account_id)
GROUP BY a.account_id,a.account_number,c.email;

CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_monthly_account_volume AS
SELECT account_id,date_trunc('month',tx_timestamp)::date AS month,
       COUNT(*) AS tx_count,SUM(amount) AS gross_volume
FROM core.transactions
GROUP BY account_id,date_trunc('month',tx_timestamp)::date
WITH DATA;
CREATE UNIQUE INDEX IF NOT EXISTS uq_mv_monthly_account_volume
ON analytics.mv_monthly_account_volume(account_id,month);
SELECT account_id,month,tx_count,gross_volume
FROM analytics.mv_monthly_account_volume ORDER BY account_id,month;


lo que aprendi:
Aprendí a crear un esquema analítico (analytics), definir vistas normales (CREATE OR REPLACE VIEW con COALESCE y LEFT JOIN) y vistas materializadas (CREATE MATERIALIZED VIEW con DATE_TRUNC), crear un índice único para actualizarlas con REFRESH MATERIALIZED VIEW CONCURRENTLY y consultar sus datos.