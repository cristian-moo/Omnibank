SELECT
    t.account_id,
    a.currency,
    t.tx_timestamp,
    t.transaction_id,
    t.amount,
    AVG(t.amount) OVER (
        PARTITION BY t.account_id
    ) AS account_avg_amount,
    AVG(t.amount) OVER (
        PARTITION BY a.currency
    ) AS currency_avg_amount,
    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp, t.transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_volume
FROM transactions t
INNER JOIN accounts a ON t.account_id = a.account_id
ORDER BY t.account_id, t.tx_timestamp, t.transaction_id;

fix:
SELECT t.transaction_id, a.account_number, a.currency, t.amount,
       ROUND(AVG(t.amount) OVER (PARTITION BY t.account_id),2) AS account_average,
       ROUND(AVG(t.amount) OVER (PARTITION BY a.currency),2) AS currency_average,
       SUM(t.amount) OVER (PARTITION BY t.account_id ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_gross_volume,
       ROUND(t.amount - AVG(t.amount) OVER (PARTITION BY t.account_id),2) AS account_gap
FROM core.transactions t JOIN core.accounts a USING (account_id)
ORDER BY a.account_number, t.tx_timestamp, t.transaction_id;
SELECT account_id,ROUND(AVG(amount),2) AS account_average
FROM core.transactions WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
GROUP BY account_id;
SELECT a.currency,ROUND(AVG(t.amount),2) AS currency_average
FROM core.transactions t JOIN core.accounts a USING (account_id)
WHERE a.currency='USD' GROUP BY a.currency;


lo que aprendi:
Aprendí a combinar tablas con INNER JOIN entre transacciones y cuentas para comparar el promedio por cuenta, el promedio por moneda y el total acumulado progresivo a lo largo del tiempo.