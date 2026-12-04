SELECT
    account_id,
    transaction_id,
    amount,
    SUM(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp, transaction_id
        ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
    ) AS suma_movil_dos_filas,
    AVG(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
        EXCLUDE CURRENT ROW
    ) AS promedio_otros_eventos
FROM transaction
ORDER BY
    account_id,
    tx_timestamp,
    transaction_id;
