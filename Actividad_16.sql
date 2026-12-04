BEGIN;

INSERT INTO core.transactions (
    transaction_id, 
    account_id, 
    tx_type, 
    amount, 
    tx_timestamp, 
    description
)
VALUES
    (
        '10000000-0000-0000-0000-000000000005', 
        'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 
        'WITHDRAWAL', 
        75.00, 
        '2026-10-01 10:00+00', 
        'Retiro historico de octubre'
    ),
    (
        '10000000-0000-0000-0000-000000000006', 
        'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 
        'DEPOSIT', 
        125.00, 
        '2026-10-02 10:00+00', 
        'Deposito historico de octubre'
    )
ON CONFLICT (transaction_id) DO NOTHING;

COMMIT;


WITH account_volumes AS (
    SELECT 
        a.account_id,
        a.account_number,
        a.currency,
        COALESCE(SUM(t.amount), 0) AS gross_volume
    FROM core.accounts a
    LEFT JOIN core.transactions t 
        ON a.account_id = t.account_id
    WHERE a.is_active = TRUE
    GROUP BY 
        a.account_id, 
        a.account_number, 
        a.currency
),
account_rankings AS (
    SELECT 
        account_id,
        account_number,
        currency,
        gross_volume,
        DENSE_RANK() OVER (
            PARTITION BY currency 
            ORDER BY gross_volume DESC
        ) AS rank_dense,
        NTILE(4) OVER (
            PARTITION BY currency 
            ORDER BY gross_volume DESC
        ) AS ntile_group
    FROM account_volumes
)
SELECT 
    account_number,
    currency,
    gross_volume,
    rank_dense,
    ntile_group,
    LAG(account_number) OVER (
        PARTITION BY currency 
        ORDER BY gross_volume DESC, account_number ASC
    ) AS prev_account,
    LAG(gross_volume) OVER (
        PARTITION BY currency 
        ORDER BY gross_volume DESC, account_number ASC
    ) AS prev_volume,
    LEAD(account_number) OVER (
        PARTITION BY currency 
        ORDER BY gross_volume DESC, account_number ASC
    ) AS next_account,
    LEAD(gross_volume) OVER (
        PARTITION BY currency 
        ORDER BY gross_volume DESC, account_number ASC
    ) AS next_volume
FROM account_rankings
ORDER BY currency, rank_dense, account_number;


SELECT 
    COUNT(*) AS total_classified_accounts
FROM core.accounts 
WHERE is_active = TRUE;


SELECT 
    COUNT(*) AS total_transactions_count
FROM core.transactions;