-- Validation Query: Identify and quantify transactions occurring before a user's signup_date
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS invalid_transactions,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS invalid_pct,
    COUNT(DISTINCT CASE WHEN t.txn_date < u.signup_date THEN t.user_id END) AS affected_users
FROM transactions t
JOIN users u ON t.user_id = u.user_id;

-- Question a: What are the headline valid transaction volume, total TPV (KES), and average transaction value?
SELECT
    COUNT(t.txn_id) AS valid_txn_count,
    COUNT(DISTINCT t.user_id) AS active_transacting_users,
    ROUND(SUM(t.amount), 2) AS total_tpv_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_value_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date;

-- Question b: How does valid Total Payment Volume (TPV) and transaction count break down by product?
SELECT
    t.product,
    COUNT(t.txn_id) AS txn_count,
    ROUND(100.0 * COUNT(t.txn_id) / SUM(COUNT(t.txn_id)) OVER (), 2) AS txn_share_pct,
    ROUND(SUM(t.amount), 2) AS total_tpv_kes,
    ROUND(AVG(t.amount), 2) AS avg_amount_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY t.product
ORDER BY total_tpv_kes DESC;

-- Question c: How many users and valid transactions come from each county?
SELECT
    u.county,
    COUNT(DISTINCT u.user_id) AS total_users,
    COUNT(DISTINCT t.user_id) AS active_users,
    COUNT(t.txn_id) AS valid_txns,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_tpv_kes
FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id
    AND t.txn_date >= u.signup_date
GROUP BY u.county
ORDER BY total_tpv_kes DESC;

-- Question d: Which acquisition channel drives the highest user activation and TPV per user?
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS signed_up_users,
    COUNT(DISTINCT t.user_id) AS activated_users,
    ROUND(100.0 * COUNT(DISTINCT t.user_id) / COUNT(DISTINCT u.user_id), 2) AS activation_rate_pct,
    ROUND(COALESCE(SUM(t.amount), 0) / COUNT(DISTINCT u.user_id), 2) AS tpv_per_signup_kes
FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id
    AND t.txn_date >= u.signup_date
GROUP BY u.acquisition_channel
ORDER BY activation_rate_pct DESC;

-- Question e: What is the monthly trend in valid signups, active users, and transaction volume?
SELECT
    STRFTIME('%Y-%m', t.txn_date) AS txn_month,
    COUNT(DISTINCT t.user_id) AS monthly_active_users,
    COUNT(t.txn_id) AS valid_txns,
    ROUND(SUM(t.amount), 2) AS monthly_tpv_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY txn_month
ORDER BY txn_month;

-- Question f: What are the conversion counts and rates across experiment groups A and B?
SELECT
    e."group" AS experiment_group,
    COUNT(e.user_id) AS total_users,
    SUM(e.converted) AS converted_users,
    ROUND(100.0 * AVG(e.converted), 2) AS conversion_rate_pct
FROM experiment e
GROUP BY e."group"
ORDER BY e."group";

-- Question g: What is the month-over-month TPV growth rate and growth status? (Uses CTE, CASE WHEN, and LAG)
WITH monthly_tpv AS (
    SELECT
        STRFTIME('%Y-%m', t.txn_date) AS txn_month,
        ROUND(SUM(t.amount), 2) AS tpv_kes
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY txn_month
),
tpv_with_lag AS (
    SELECT
        txn_month,
        tpv_kes,
        LAG(tpv_kes) OVER (ORDER BY txn_month) AS prev_month_tpv
    FROM monthly_tpv
)
SELECT
    txn_month,
    tpv_kes,
    prev_month_tpv,
    ROUND(100.0 * (tpv_kes - prev_month_tpv) / prev_month_tpv, 2) AS mom_growth_pct,
    CASE
        WHEN prev_month_tpv IS NULL THEN 'Baseline Month'
        WHEN tpv_kes > prev_month_tpv THEN 'Growth'
        WHEN tpv_kes < prev_month_tpv THEN 'Contraction'
        ELSE 'Flat'
    END AS growth_status
FROM tpv_with_lag
ORDER BY txn_month;

-- Question h: What is the average time (in days) between consecutive valid transactions per user, and how are users classified by repeat cadence? (Uses CTE, CASE WHEN, and LAG)
WITH ordered_txns AS (
    SELECT
        t.user_id,
        t.txn_id,
        t.txn_date,
        LAG(t.txn_date) OVER (PARTITION BY t.user_id ORDER BY t.txn_date, t.txn_id) AS prev_txn_date
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
),
user_cadence AS (
    SELECT
        user_id,
        COUNT(*) AS valid_txn_count,
        AVG(JULIANDAY(txn_date) - JULIANDAY(prev_txn_date)) AS avg_days_between_txns
    FROM ordered_txns
    GROUP BY user_id
)
SELECT
    CASE
        WHEN valid_txn_count = 1 THEN 'One-Time User'
        WHEN avg_days_between_txns <= 14 THEN 'High Frequency (<=14d)'
        WHEN avg_days_between_txns <= 30 THEN 'Medium Frequency (15-30d)'
        ELSE 'Low Frequency (>30d)'
    END AS cadence_segment,
    COUNT(user_id) AS user_count,
    ROUND(AVG(avg_days_between_txns), 1) AS mean_inter_txn_days
FROM user_cadence
GROUP BY cadence_segment
ORDER BY user_count DESC;
