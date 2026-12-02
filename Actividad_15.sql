SELECT 
    a.account_number,
    t.transaction_id,
    t.tx_timestamp,
    t.amount AS importe,
    AVG(t.amount) OVER (
        PARTITION BY t.account_id
    ) AS promedio_cuenta,
    SUM(t.amount) OVER (
        PARTITION BY t.account_id 
        ORDER BY t.tx_timestamp, t.transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS volumen_acumulado
FROM core.transactions t
JOIN core.accounts a ON t.account_id = a.account_id
ORDER BY a.account_number, t.tx_timestamp, t.transaction_id;