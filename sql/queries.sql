-- VALIDATION: How many transactions happen BEFORE the user's signup date?
-- A transaction cannot happen before the account exists, so these rows are suspect.
SELECT
    COUNT(*)                                                         AS txns_before_signup,
    COUNT(DISTINCT t.user_id)                                        AS users_affected,
    (SELECT COUNT(*) FROM transactions)                              AS total_txns,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM transactions), 1) AS pct_of_txns
FROM transactions AS t
JOIN users AS u ON u.user_id = t.user_id
WHERE t.txn_date < u.signup_date;



-- VALID TRANSACTIONS: keep only transactions on or after the user's signup date.
-- Used for KPIs, RFM and cohorts. The raw transactions table is not changed.
DROP VIEW IF EXISTS valid_transactions;
CREATE VIEW valid_transactions AS
SELECT t.*
FROM transactions AS t
JOIN users AS u ON u.user_id = t.user_id
WHERE t.txn_date >= u.signup_date;



-- VALID TRANSACTIONS: keep only transactions on or after the user's signup date.
-- Used for KPIs, RFM and cohorts. The raw transactions table is not changed.
DROP VIEW IF EXISTS valid_transactions;
CREATE VIEW valid_transactions AS
SELECT t.*
FROM transactions AS t
JOIN users AS u ON u.user_id = t.user_id
WHERE t.txn_date >= u.signup_date;
