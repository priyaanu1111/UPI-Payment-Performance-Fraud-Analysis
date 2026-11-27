SHOW VARIABLES LIKE 'local_infile';
USE upi_analytics;
LOAD DATA LOCAL INFILE
'C:/Users/anu73/OneDrive/upi_tranjections_cleaned.csv'
INTO TABLE upi_import_staging
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;
SELECT COUNT(*) AS imported_rows
FROM upi_import_staging;
SELECT
    transaction_id,
    raw_timestamp,
    transaction_type,
    merchant_category,
    amount_inr,
    transaction_status,
    sender_bank,
    raw_transaction_date,
    transaction_hour
FROM upi_import_staging
LIMIT 5;
SELECT *
FROM upi_import_staging
LIMIT 1;
SELECT COUNT(*) FROM upi_transactions;
INSERT INTO upi_transactions (
    transaction_id,
    transaction_timestamp,
    transaction_type,
    merchant_category,
    amount_inr,
    transaction_status,
    sender_age_group,
    receiver_age_group,
    sender_state,
    sender_bank,
    receiver_bank,
    device_type,
    network_type,
    fraud_flag,
    hour_of_day,
    day_of_week,
    is_weekend,
    transaction_date,
    transaction_hour,
    amount_bucket,
    late_night_flag,
    high_value_flag
)
SELECT
    transaction_id,
    STR_TO_DATE(raw_timestamp, '%Y-%m-%d %H:%i:%s'),
    transaction_type,
    merchant_category,
    CAST(amount_inr AS DECIMAL(12,2)),
    transaction_status,
    sender_age_group,
    receiver_age_group,
    sender_state,
    sender_bank,
    receiver_bank,
    device_type,
    network_type,
    CAST(fraud_flag AS UNSIGNED),
    CAST(hour_of_day AS UNSIGNED),
    day_of_week,
    is_weekend,
    STR_TO_DATE(high_value_flag, '%Y-%m-%d'),
    CAST(raw_transaction_date AS UNSIGNED),
    transaction_hour,
    amount_bucket,
    late_night_flag
FROM upi_import_staging;
SELECT
    transaction_status,
    COUNT(*) AS total
FROM upi_transactions
GROUP BY transaction_status;
SELECT
    fraud_flag,
    COUNT(*) AS total
FROM upi_transactions
GROUP BY fraud_flag;
SELECT
    COUNT(*) AS total_transactions,
    SUM(amount_inr) AS total_transaction_amount,
    ROUND(AVG(amount_inr), 2) AS average_transaction_amount,
    SUM(CASE WHEN transaction_status = 'SUCCESS' THEN 1 ELSE 0 END) AS successful_transactions,
    ROUND(
        SUM(CASE WHEN transaction_status = 'SUCCESS' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS success_rate_percentage
FROM upi_transactions;
SELECT
    sender_bank,
    COUNT(*) AS total_transactions,
    SUM(CASE
        WHEN transaction_status = 'FAILED' THEN 1
        ELSE 0
    END) AS failed_transactions,
    ROUND(
        SUM(CASE
            WHEN transaction_status = 'FAILED' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS failure_rate_percentage
FROM upi_transactions
GROUP BY sender_bank
ORDER BY failure_rate_percentage DESC;
SELECT
    transaction_hour,
    COUNT(*) AS total_transactions,
    SUM(CASE
        WHEN transaction_status = 'SUCCESS' THEN 1
        ELSE 0
    END) AS successful_transactions,
    SUM(CASE
        WHEN transaction_status = 'FAILED' THEN 1
        ELSE 0
    END) AS failed_transactions
FROM upi_transactions
GROUP BY transaction_hour
ORDER BY transaction_hour;
SELECT
    transaction_type,
    COUNT(*) AS total_transactions,
    SUM(fraud_flag) AS fraud_transactions,
    ROUND(
        SUM(fraud_flag) * 100.0 / COUNT(*), 3
    ) AS fraud_rate_percentage
FROM upi_transactions
GROUP BY transaction_type
ORDER BY fraud_rate_percentage DESC;
SELECT
    device_type,
    COUNT(*) AS total_transactions,
    SUM(fraud_flag) AS fraud_transactions,
    ROUND(
        SUM(fraud_flag) * 100.0 / COUNT(*), 3
    ) AS fraud_rate_percentage
FROM upi_transactions
GROUP BY device_type
ORDER BY fraud_rate_percentage DESC;
SELECT
    network_type,
    COUNT(*) AS total_transactions,
    SUM(CASE
        WHEN transaction_status = 'SUCCESS' THEN 1
        ELSE 0
    END) AS successful_transactions,
    SUM(CASE
        WHEN transaction_status = 'FAILED' THEN 1
        ELSE 0
    END) AS failed_transactions,
    ROUND(
        SUM(CASE
            WHEN transaction_status = 'FAILED' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS failure_rate_percentage
FROM upi_transactions
GROUP BY network_type
ORDER BY failure_rate_percentage DESC;
SELECT
    amount_bucket,
    COUNT(*) AS total_transactions,
    ROUND(AVG(amount_inr), 2) AS average_amount,
    SUM(CASE
        WHEN transaction_status = 'SUCCESS' THEN 1
        ELSE 0
    END) AS successful_transactions,
    SUM(CASE
        WHEN transaction_status = 'FAILED' THEN 1
        ELSE 0
    END) AS failed_transactions,
    ROUND(
        SUM(CASE
            WHEN transaction_status = 'FAILED' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS failure_rate_percentage
FROM upi_transactions
GROUP BY amount_bucket
ORDER BY failure_rate_percentage DESC;
SELECT
    late_night_flag,
    COUNT(*) AS total_transactions,
    SUM(CASE
        WHEN transaction_status = 'SUCCESS' THEN 1
        ELSE 0
    END) AS successful_transactions,
    SUM(CASE
        WHEN transaction_status = 'FAILED' THEN 1
        ELSE 0
    END) AS failed_transactions,
    ROUND(
        SUM(CASE
            WHEN transaction_status = 'FAILED' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS failure_rate_percentage,
    SUM(fraud_flag) AS fraud_flagged_transactions
FROM upi_transactions
GROUP BY late_night_flag;
SELECT
    COUNT(*) AS total_rows,
    SUM(transaction_id IS NULL) AS null_transaction_ids,
    SUM(transaction_timestamp IS NULL) AS null_timestamps,
    SUM(amount_inr IS NULL) AS null_amounts,
    SUM(transaction_status IS NULL) AS null_statuses,
    SUM(fraud_flag IS NULL) AS null_fraud_flags
FROM upi_transactions;