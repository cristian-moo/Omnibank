SELECT
    account_id,
    tx_timestamp,
    transaction_id,
    amount,
    AVG(amount) OVER (
        PARTITION BY account_id
    ) AS account_avg_amount,
    SUM(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_volume
FROM
    transaction
ORDER BY
    account_id,
    tx_timestamp,
    transaction_id;

SELECT
    account_id,
    COUNT(*) AS total_events,
    AVG(amount) AS control_avg_amount,
    SUM(amount) AS control_total_amount
FROM
    transaction
GROUP BY
    account_id
ORDER BY
    account_id;

-- ==========================================
-- Lo que aprendi (Actividad 15)
-- ==========================================
-- - Use funciones de ventana (AVG y SUM con OVER) para calcular metricas acumuladas y por particion sin colapsar las filas del detalle.
-- - Defini marcos de ventana con PARTITION BY, ORDER BY y ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW para obtener un acumulado progresivo.
-- - Compare los resultados de funciones de ventana contra consultas tradicionales con GROUP BY para validar totales de control por cuenta.