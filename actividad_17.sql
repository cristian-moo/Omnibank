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


fix:
SELECT account_id, transaction_id, amount,
       SUM(amount) OVER (PARTITION BY account_id ORDER BY tx_timestamp, transaction_id
                         ROWS BETWEEN 1 PRECEDING AND CURRENT ROW) AS last_two_gross,
       AVG(amount) OVER (PARTITION BY account_id ORDER BY tx_timestamp, transaction_id
                         ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
                         EXCLUDE CURRENT ROW) AS other_movements_average
FROM core.transactions ORDER BY account_id, tx_timestamp, transaction_id;

lo que aprendi: Aprendí a definir marcos de ventana deslizantes con ROWS BETWEEN 1 PRECEDING AND CURRENT ROW para sumas móviles, y a excluir la fila actual de un promedio usando ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING EXCLUDE CURRENT ROW.