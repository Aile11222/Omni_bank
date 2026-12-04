WITH monthly_account_summary AS (
    SELECT 
        a.account_id,
        a.account_number,
        a.currency,
        DATE_TRUNC('month', t.tx_timestamp)::date AS tx_month,
        SUM(t.amount) AS monthly_gross_volume,
        COUNT(t.transaction_id) AS monthly_tx_count
    FROM core.accounts a
    INNER JOIN core.transactions t 
        ON a.account_id = t.account_id
    WHERE a.is_active = TRUE
    GROUP BY 
        a.account_id,
        a.account_number,
        a.currency,
        DATE_TRUNC('month', t.tx_timestamp)::date
)
SELECT 
    account_number,
    currency,
    tx_month,
    monthly_gross_volume,
    monthly_tx_count,
    LAG(tx_month) OVER (
        PARTITION BY account_id 
        ORDER BY tx_month ASC
    ) AS prev_observed_month,
    LAG(monthly_gross_volume) OVER (
        PARTITION BY account_id 
        ORDER BY tx_month ASC
    ) AS prev_observed_volume,
    monthly_gross_volume - LAG(monthly_gross_volume) OVER (
        PARTITION BY account_id 
        ORDER BY tx_month ASC
    ) AS volume_change
FROM monthly_account_summary
ORDER BY account_number, tx_month;


SELECT 
    DATE_TRUNC('month', tx_timestamp)::date AS month,
    COUNT(DISTINCT account_id) AS active_accounts_with_activity,
    COUNT(*) AS total_transactions
FROM core.transactions
GROUP BY DATE_TRUNC('month', tx_timestamp)::date
ORDER BY month;