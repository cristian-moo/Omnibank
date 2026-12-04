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



fix:
SELECT t.transaction_id,a.account_number,t.tx_timestamp,t.amount,
       ROUND(AVG(t.amount) OVER (PARTITION BY t.account_id),2) AS account_average,
       SUM(t.amount) OVER (
         PARTITION BY t.account_id
         ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_gross_volume
FROM core.transactions t
JOIN core.accounts a ON a.account_id=t.account_id
ORDER BY a.account_number,t.tx_timestamp,t.transaction_id;

SELECT COUNT(*) AS recorded_events FROM core.transactions;
SELECT a.account_number,t.amount,t.tx_timestamp
FROM core.transactions t JOIN core.accounts a USING(account_id)
WHERE a.account_number='ACCT-1001'
ORDER BY t.tx_timestamp,t.transaction_id;

lo que aprendi:
 Use funciones de ventana (AVG y SUM con OVER) para calcular metricas acumuladas y por particion sin colapsar las filas del detalle.
 Defini marcos de ventana con PARTITION BY, ORDER BY y ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW para obtener un acumulado progresivo.
Compare los resultados de funciones de ventana contra consultas tradicionales con GROUP BY para validar totales de control por cuenta.