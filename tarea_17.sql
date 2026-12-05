SELECT
    account_id,
    transaction_id,
    tx_timestamp,
    amount,
    SUM(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS accumulated_rows,
    SUM(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS accumulated_range
FROM core.transactions
ORDER BY
    account_id,
    tx_timestamp,
    transaction_id;

WITH diagnostic_events (event_id, tx_timestamp, amount) AS (
    VALUES
        (1, TIMESTAMP '2026-01-01 10:00:00', 10),
        (2, TIMESTAMP '2026-01-01 10:00:00', 20),
        (3, TIMESTAMP '2026-01-01 10:00:00', 30)
)
SELECT
    event_id,
    tx_timestamp,
    amount,
    SUM(amount) OVER (
        ORDER BY tx_timestamp, event_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS accumulated_rows,
    SUM(amount) OVER (
        ORDER BY tx_timestamp
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS accumulated_range
FROM diagnostic_events
ORDER BY
    tx_timestamp,
    event_id;

fix:
SELECT account_id, transaction_id, tx_timestamp, amount,
       SUM(amount) OVER (
         PARTITION BY account_id ORDER BY tx_timestamp, transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS rows_total,
       SUM(amount) OVER (
         PARTITION BY account_id ORDER BY tx_timestamp
         RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS range_total
FROM core.transactions
ORDER BY account_id, tx_timestamp, transaction_id;

-- Control diagnóstico aislado: dos filas comparten marca temporal.
WITH sample(id, at_time, amount) AS (
 VALUES (1, TIMESTAMPTZ '2026-09-01 10:00+00',10::numeric),
        (2, TIMESTAMPTZ '2026-09-01 10:00+00',20::numeric),
        (3, TIMESTAMPTZ '2026-09-02 10:00+00',30::numeric)
)
SELECT id, amount,
 SUM(amount) OVER (ORDER BY at_time,id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rows_total,
 SUM(amount) OVER (ORDER BY at_time RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS range_total
FROM sample ORDER BY id;

lo que aprendi:Aprendí a comparar el comportamiento de ROWS frente a RANGE en sumas acumuladas, tanto sobre movimientos por cuenta como en datos de prueba con marcas de tiempo repetidas.