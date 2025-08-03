-- Fraud Detection Analytics Database Schema
-- This file contains the complete SQL schema and sample data for the fraud detection system

-- =====================================
-- DATABASE CREATION AND SETUP
-- =====================================

CREATE DATABASE FraudDetectionDB;
USE FraudDetectionDB;

-- =====================================
-- TABLE STRUCTURES
-- =====================================

-- Customers table with risk profiling
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    registration_date DATE NOT NULL,
    customer_type ENUM('Premium', 'Standard', 'Basic') DEFAULT 'Standard',
    risk_score DECIMAL(3,2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_risk_score (risk_score),
    INDEX idx_customer_type (customer_type),
    INDEX idx_registration_date (registration_date)
);

-- Enhanced Transactions table with comprehensive fraud detection fields
CREATE TABLE Transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    transaction_date DATETIME NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    transaction_type ENUM('Purchase', 'Transfer', 'Withdrawal', 'Deposit') NOT NULL,
    payment_method ENUM('Credit Card', 'Debit Card', 'PayPal', 'Bank Transfer', 'Wire Transfer', 'Cash') NOT NULL,
    merchant_category VARCHAR(50) NOT NULL,
    merchant_location VARCHAR(100),
    is_fraud BOOLEAN DEFAULT FALSE,
    fraud_probability DECIMAL(5,4) DEFAULT 0.0000,
    approval_status ENUM('Approved', 'Declined', 'Under Review', 'Pending') DEFAULT 'Pending',
    review_required BOOLEAN DEFAULT FALSE,
    risk_factors TEXT,
    ip_address VARCHAR(45),
    device_fingerprint VARCHAR(255),
    geolocation VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE,
    INDEX idx_transaction_date (transaction_date),
    INDEX idx_amount (amount),
    INDEX idx_fraud_status (is_fraud),
    INDEX idx_approval_status (approval_status),
    INDEX idx_customer_date (customer_id, transaction_date),
    INDEX idx_merchant_category (merchant_category)
);

-- Fraud Rules table for storing detection rules
CREATE TABLE FraudRules (
    rule_id INT PRIMARY KEY AUTO_INCREMENT,
    rule_name VARCHAR(100) NOT NULL,
    rule_description TEXT,
    rule_condition TEXT NOT NULL,
    risk_weight DECIMAL(3,2) DEFAULT 1.00,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Audit log for tracking all fraud-related actions
CREATE TABLE FraudAuditLog (
    audit_id INT PRIMARY KEY AUTO_INCREMENT,
    transaction_id INT,
    action_type ENUM('Detection', 'Review', 'Approval', 'Decline', 'Update') NOT NULL,
    previous_status VARCHAR(50),
    new_status VARCHAR(50),
    analyst_id VARCHAR(50),
    notes TEXT,
    confidence_score DECIMAL(5,4),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (transaction_id) REFERENCES Transactions(transaction_id) ON DELETE CASCADE,
    INDEX idx_transaction_audit (transaction_id),
    INDEX idx_action_type (action_type),
    INDEX idx_audit_date (created_at)
);

-- =====================================
-- SAMPLE DATA INSERTION
-- =====================================

-- Insert sample customers with varying risk profiles
INSERT INTO Customers (customer_name, email, phone, registration_date, customer_type, risk_score) VALUES
('John Smith', 'john.smith@email.com', '555-0101', '2024-01-15', 'Premium', 0.25),
('Sarah Johnson', 'sarah.j@email.com', '555-0102', '2024-02-20', 'Standard', 0.15),
('Mike Wilson', 'mike.wilson@email.com', '555-0103', '2024-03-10', 'Standard', 0.45),
('Lisa Brown', 'lisa.brown@email.com', '555-0104', '2024-01-25', 'Premium', 0.10),
('David Lee', 'david.lee@email.com', '555-0105', '2024-04-05', 'Standard', 0.85),
('Emma Davis', 'emma.davis@email.com', '555-0106', '2024-02-12', 'Basic', 0.35),
('Robert Chen', 'robert.chen@email.com', '555-0107', '2024-03-18', 'Premium', 0.20),
('Jennifer Lopez', 'jennifer.l@email.com', '555-0108', '2024-01-30', 'Standard', 0.18),
('Michael Chang', 'michael.chang@email.com', '555-0109', '2024-04-02', 'Basic', 0.22),
('Amanda White', 'amanda.white@email.com', '555-0110', '2024-02-28', 'Premium', 0.12);

-- Insert comprehensive sample transactions
INSERT INTO Transactions (customer_id, transaction_date, amount, transaction_type, payment_method, merchant_category, merchant_location, is_fraud, fraud_probability, approval_status, review_required, risk_factors, ip_address, geolocation) VALUES
(1, '2024-07-01 10:30:00', 250.00, 'Purchase', 'Credit Card', 'Electronics', 'New York, NY', FALSE, 0.0845, 'Approved', FALSE, 'None', '192.168.1.100', 'New York, NY'),
(2, '2024-07-01 11:15:00', 1500.00, 'Purchase', 'Debit Card', 'Jewelry', 'Los Angeles, CA', TRUE, 0.8932, 'Declined', TRUE, 'High amount, unusual location', '10.0.0.50', 'Los Angeles, CA'),
(3, '2024-07-01 14:22:00', 75.50, 'Purchase', 'PayPal', 'Grocery', 'Chicago, IL', FALSE, 0.0234, 'Approved', FALSE, 'None', '172.16.0.25', 'Chicago, IL'),
(4, '2024-07-01 16:45:00', 3200.00, 'Transfer', 'Bank Transfer', 'Investment', 'Miami, FL', TRUE, 0.9245, 'Under Review', TRUE, 'Very high amount, suspicious timing', '203.0.113.15', 'Miami, FL'),
(5, '2024-07-01 18:10:00', 45.99, 'Purchase', 'Credit Card', 'Subscription', 'Seattle, WA', FALSE, 0.0156, 'Approved', FALSE, 'None', '198.51.100.30', 'Seattle, WA'),
(1, '2024-07-02 09:20:00', 500.00, 'Purchase', 'Credit Card', 'Travel', 'New York, NY', FALSE, 0.1234, 'Approved', FALSE, 'Slight increase from normal', '192.168.1.100', 'New York, NY'),
(3, '2024-07-02 12:30:00', 2100.00, 'Purchase', 'Credit Card', 'Electronics', 'Chicago, IL', TRUE, 0.8756, 'Declined', TRUE, 'High amount, rapid succession', '172.16.0.25', 'Chicago, IL'),
(2, '2024-07-02 15:45:00', 89.99, 'Purchase', 'Debit Card', 'Clothing', 'Los Angeles, CA', FALSE, 0.0345, 'Approved', FALSE, 'None', '10.0.0.50', 'Los Angeles, CA'),
(4, '2024-07-02 17:25:00', 125.00, 'Purchase', 'PayPal', 'Books', 'Miami, FL', FALSE, 0.0456, 'Approved', FALSE, 'Normal transaction', '203.0.113.15', 'Miami, FL'),
(5, '2024-07-02 19:50:00', 4500.00, 'Transfer', 'Wire Transfer', 'Real Estate', 'Unknown', TRUE, 0.9534, 'Under Review', TRUE, 'Extremely high amount, location masking', '0.0.0.0', 'Unknown'),
(6, '2024-07-03 08:15:00', 890.00, 'Purchase', 'Credit Card', 'Electronics', 'Boston, MA', FALSE, 0.2134, 'Approved', FALSE, 'Moderate amount', '192.0.2.100', 'Boston, MA'),
(7, '2024-07-03 11:45:00', 2750.00, 'Purchase', 'Credit Card', 'Luxury', 'Las Vegas, NV', TRUE, 0.8723, 'Declined', TRUE, 'High-risk location, luxury goods', '198.51.100.75', 'Las Vegas, NV'),
(8, '2024-07-03 13:20:00', 156.75, 'Purchase', 'Debit Card', 'Grocery', 'Portland, OR', FALSE, 0.0278, 'Approved', FALSE, 'None', '203.0.113.200', 'Portland, OR'),
(9, '2024-07-03 16:30:00', 67.50, 'Purchase', 'PayPal', 'Coffee', 'San Francisco, CA', FALSE, 0.0123, 'Approved', FALSE, 'None', '192.0.2.150', 'San Francisco, CA'),
(10, '2024-07-03 20:10:00', 3100.00, 'Transfer', 'Bank Transfer', 'Investment', 'Houston, TX', TRUE, 0.9012, 'Under Review', TRUE, 'High amount, late hour transaction', '198.51.100.125', 'Houston, TX');

-- Insert fraud detection rules
INSERT INTO FraudRules (rule_name, rule_description, rule_condition, risk_weight, is_active) VALUES
('High Value Transaction', 'Flags transactions above $2000', 'amount > 2000', 0.75, TRUE),
('Unusual Time', 'Flags transactions outside business hours (10 PM - 6 AM)', 'HOUR(transaction_date) > 22 OR HOUR(transaction_date) < 6', 0.50, TRUE),
('Multiple Same Day', 'Flags customers with more than 3 transactions in one day', 'COUNT(*) > 3 per customer per day', 0.60, TRUE),
('High Risk Customer', 'Flags transactions from customers with risk score > 0.7', 'customer_risk_score > 0.7', 0.80, TRUE),
('Suspicious Location', 'Flags transactions from high-risk geographical locations', 'location IN (high_risk_locations)', 0.65, TRUE),
('Rapid Succession', 'Flags multiple transactions within 10 minutes', 'time_between_transactions < 10 minutes', 0.70, TRUE);

-- =====================================
-- ADVANCED ANALYTICS VIEWS
-- =====================================

-- Comprehensive fraud analytics view
CREATE VIEW fraud_analytics_summary AS
SELECT 
    DATE(transaction_date) as analysis_date,
    COUNT(*) as total_transactions,
    COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) as fraud_transactions,
    COUNT(CASE WHEN approval_status = 'Approved' THEN 1 END) as approved_transactions,
    COUNT(CASE WHEN approval_status = 'Declined' THEN 1 END) as declined_transactions,
    COUNT(CASE WHEN approval_status = 'Under Review' THEN 1 END) as under_review_transactions,
    ROUND((COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) * 100.0 / COUNT(*)), 2) as fraud_rate_percent,
    ROUND((COUNT(CASE WHEN approval_status = 'Approved' THEN 1 END) * 100.0 / COUNT(*)), 2) as approval_rate_percent,
    ROUND(AVG(amount), 2) as avg_transaction_amount,
    ROUND(AVG(CASE WHEN is_fraud = TRUE THEN amount END), 2) as avg_fraud_amount,
    ROUND(STDDEV(amount), 2) as amount_std_deviation,
    MIN(amount) as min_amount,
    MAX(amount) as max_amount
FROM Transactions
GROUP BY DATE(transaction_date)
ORDER BY analysis_date DESC;

-- Customer risk profile view
CREATE VIEW customer_risk_profiles AS
SELECT 
    c.customer_id,
    c.customer_name,
    c.customer_type,
    c.risk_score as base_risk_score,
    COUNT(t.transaction_id) as total_transactions,
    COUNT(CASE WHEN t.is_fraud = TRUE THEN 1 END) as fraud_count,
    ROUND(AVG(t.amount), 2) as avg_transaction_amount,
    ROUND(AVG(t.fraud_probability), 4) as avg_fraud_probability,
    ROUND((COUNT(CASE WHEN t.is_fraud = TRUE THEN 1 END) * 100.0 / COUNT(t.transaction_id)), 2) as customer_fraud_rate,
    CASE 
        WHEN AVG(c.risk_score) > 0.8 THEN 'CRITICAL'
        WHEN AVG(c.risk_score) > 0.6 THEN 'HIGH'
        WHEN AVG(c.risk_score) > 0.3 THEN 'MEDIUM'
        ELSE 'LOW'
    END as risk_category,
    MAX(t.transaction_date) as last_transaction_date
FROM Customers c
LEFT JOIN Transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.customer_name, c.customer_type, c.risk_score
ORDER BY avg_fraud_probability DESC, customer_fraud_rate DESC;

-- Transaction pattern analysis view
CREATE VIEW transaction_patterns AS
SELECT 
    merchant_category,
    payment_method,
    COUNT(*) as transaction_count,
    COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) as fraud_count,
    ROUND((COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) * 100.0 / COUNT(*)), 2) as category_fraud_rate,
    ROUND(AVG(amount), 2) as avg_amount,
    ROUND(STDDEV(amount), 2) as amount_variation,
    ROUND(AVG(fraud_probability), 4) as avg_fraud_probability,
    MIN(amount) as min_amount,
    MAX(amount) as max_amount,
    COUNT(DISTINCT customer_id) as unique_customers
FROM Transactions
GROUP BY merchant_category, payment_method
HAVING COUNT(*) >= 2  -- Only include combinations with at least 2 transactions
ORDER BY category_fraud_rate DESC, fraud_count DESC;

-- =====================================
-- STORED PROCEDURES FOR ANALYTICS
-- =====================================

DELIMITER //

-- Procedure to calculate comprehensive KPIs
CREATE PROCEDURE CalculateFraudKPIs()
BEGIN
    SELECT 
        'Fraud Detection KPIs' as report_title,
        COUNT(*) as total_transactions,
        COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) as fraud_transactions,
        ROUND((COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) * 100.0 / COUNT(*)), 2) as fraud_rate_percent,
        COUNT(CASE WHEN approval_status = 'Approved' THEN 1 END) as approved_transactions,
        ROUND((COUNT(CASE WHEN approval_status = 'Approved' THEN 1 END) * 100.0 / COUNT(*)), 2) as approval_rate_percent,
        COUNT(CASE WHEN is_fraud = FALSE AND approval_status = 'Approved' THEN 1 END) as good_user_approved,
        COUNT(CASE WHEN is_fraud = FALSE THEN 1 END) as legitimate_transactions,
        ROUND((COUNT(CASE WHEN is_fraud = FALSE AND approval_status = 'Approved' THEN 1 END) * 100.0 / 
               COUNT(CASE WHEN is_fraud = FALSE THEN 1 END)), 2) as good_user_approval_rate,
        ROUND(AVG(amount), 2) as avg_transaction_amount,
        ROUND(AVG(fraud_probability), 4) as avg_fraud_probability,
        COUNT(CASE WHEN review_required = TRUE THEN 1 END) as transactions_requiring_review
    FROM Transactions;
END //

-- Procedure for advanced statistical analysis
CREATE PROCEDURE PerformStatisticalAnalysis()
BEGIN
    -- Descriptive statistics
    SELECT 
        'Statistical Summary' as analysis_type,
        COUNT(*) as sample_size,
        ROUND(AVG(amount), 2) as mean_amount,
        ROUND(STDDEV(amount), 2) as standard_deviation,
        MIN(amount) as minimum_amount,
        MAX(amount) as maximum_amount,
        (SELECT ROUND(amount, 2) FROM Transactions ORDER BY amount LIMIT 1 OFFSET (SELECT FLOOR(COUNT(*)/2) FROM Transactions)) as median_amount,
        ROUND(AVG(CASE WHEN is_fraud = TRUE THEN amount END), 2) as mean_fraud_amount,
        ROUND(AVG(CASE WHEN is_fraud = FALSE THEN amount END), 2) as mean_legitimate_amount,
        ROUND(
            (SUM((amount - (SELECT AVG(amount) FROM Transactions)) * 
                 (CASE WHEN is_fraud THEN 1 ELSE 0 END - (SELECT AVG(CASE WHEN is_fraud THEN 1 ELSE 0 END) FROM Transactions)))) /
            (COUNT(*) * STDDEV(amount) * STDDEV(CASE WHEN is_fraud THEN 1 ELSE 0 END)), 3
        ) as amount_fraud_correlation
    FROM Transactions;
END //

-- Procedure for trend analysis
CREATE PROCEDURE AnalyzeFraudTrends(IN days_back INT)
BEGIN
    SELECT 
        DATE(transaction_date) as date,
        COUNT(*) as total_transactions,
        COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) as fraud_count,
        ROUND((COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) * 100.0 / COUNT(*)), 2) as daily_fraud_rate,
        ROUND(AVG(amount), 2) as avg_daily_amount,
        COUNT(DISTINCT customer_id) as unique_customers,
        COUNT(CASE WHEN approval_status = 'Under Review' THEN 1 END) as pending_reviews
    FROM Transactions
    WHERE transaction_date >= DATE_SUB(CURDATE(), INTERVAL days_back DAY)
    GROUP BY DATE(transaction_date)
    ORDER BY date DESC;
END //

DELIMITER ;

-- =====================================
-- ADVANCED FRAUD DETECTION QUERIES
-- =====================================

-- Query 1: Comprehensive Fraud Rate Analysis
SELECT 
    'Overall Fraud Metrics' as metric_category,
    ROUND((COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) * 100.0 / COUNT(*)), 2) as fraud_rate_percent,
    COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) as total_fraud_cases,
    COUNT(*) as total_transactions,
    ROUND((COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) * 100.0 / COUNT(*)), 2) as incoming_pressure_percent,
    ROUND((COUNT(CASE WHEN approval_status = 'Approved' THEN 1 END) * 100.0 / COUNT(*)), 2) as final_approval_rate,
    ROUND((COUNT(CASE WHEN is_fraud = FALSE AND approval_status = 'Approved' THEN 1 END) * 100.0 / 
           COUNT(CASE WHEN is_fraud = FALSE THEN 1 END)), 2) as good_user_approval_rate
FROM Transactions

UNION ALL

-- Query 2: Time-based Pattern Analysis
SELECT 
    CONCAT('Hour ', HOUR(transaction_date)) as metric_category,
    ROUND((COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) * 100.0 / COUNT(*)), 2) as fraud_rate_percent,
    COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) as total_fraud_cases,
    COUNT(*) as total_transactions,
    ROUND(AVG(amount), 2) as avg_amount,
    ROUND(AVG(fraud_probability), 4) as avg_fraud_probability,
    COUNT(CASE WHEN review_required = TRUE THEN 1 END) as reviews_required
FROM Transactions
GROUP BY HOUR(transaction_date)
HAVING COUNT(*) > 0
ORDER BY fraud_rate_percent DESC;

-- Query 3: Advanced Customer Segmentation
WITH customer_stats AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        c.risk_score,
        COUNT(t.transaction_id) as transaction_count,
        AVG(t.amount) as avg_amount,
        COUNT(CASE WHEN t.is_fraud = TRUE THEN 1 END) as fraud_count,
        MAX(t.transaction_date) as last_transaction,
        DATEDIFF(CURDATE(), MAX(t.transaction_date)) as days_since_last_transaction
    FROM Customers c
    LEFT JOIN Transactions t ON c.customer_id = t.customer_id
    GROUP BY c.customer_id, c.customer_name, c.risk_score
)
SELECT 
    customer_name,
    CASE 
        WHEN risk_score > 0.8 THEN 'CRITICAL RISK'
        WHEN risk_score > 0.6 THEN 'HIGH RISK'
        WHEN risk_score > 0.3 THEN 'MEDIUM RISK'
        ELSE 'LOW RISK'
    END as risk_category,
    transaction_count,
    ROUND(avg_amount, 2) as avg_transaction_amount,
    fraud_count,
    ROUND((fraud_count * 100.0 / NULLIF(transaction_count, 0)), 2) as personal_fraud_rate,
    days_since_last_transaction,
    CASE 
        WHEN days_since_last_transaction > 30 THEN 'INACTIVE'
        WHEN transaction_count > 10 THEN 'HIGH ACTIVITY'
        WHEN transaction_count > 5 THEN 'MODERATE ACTIVITY'
        ELSE 'LOW ACTIVITY'
    END as activity_level
FROM customer_stats
ORDER BY risk_score DESC, fraud_count DESC;

-- Query 4: Geographic and Payment Method Risk Analysis
SELECT 
    COALESCE(geolocation, 'Unknown') as location,
    payment_method,
    COUNT(*) as transaction_count,  
    COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) as fraud_count,
    ROUND((COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) * 100.0 / COUNT(*)), 2) as location_fraud_rate,
    ROUND(AVG(amount), 2) as avg_transaction_amount,
    ROUND(AVG(fraud_probability), 4) as avg_fraud_probability,
    COUNT(DISTINCT customer_id) as unique_customers
FROM Transactions
GROUP BY COALESCE(geolocation, 'Unknown'), payment_method
HAVING COUNT(*) >= 1
ORDER BY location_fraud_rate DESC, fraud_count DESC;

-- Query 5: Transaction Amount Distribution and Risk Correlation
WITH amount_buckets AS (
    SELECT 
        transaction_id,
        amount,
        is_fraud,
        CASE 
            WHEN amount < 100 THEN '$0-100'
            WHEN amount < 500 THEN '$100-500'
            WHEN amount < 1000 THEN '$500-1000'
            WHEN amount < 2000 THEN '$1000-2000'
            WHEN amount < 5000 THEN '$2000-5000'
            ELSE '$5000+'
        END as amount_range
    FROM Transactions
)
SELECT 
    amount_range,
    COUNT(*) as transaction_count,
    COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) as fraud_count,
    ROUND((COUNT(CASE WHEN is_fraud = TRUE THEN 1 END) * 100.0 / COUNT(*)), 2) as fraud_rate_percent,
    ROUND(AVG(amount), 2) as avg_amount_in_range,
    ROUND(MIN(amount), 2) as min_amount,
    ROUND(MAX(amount), 2) as max_amount
FROM amount_buckets
GROUP BY amount_range
ORDER BY 
    CASE amount_range
        WHEN '$0-100' THEN 1
        WHEN '$100-500' THEN 2
        WHEN '$500-1000' THEN 3
        WHEN '$1000-2000' THEN 4
        WHEN '$2000-5000' THEN 5
        WHEN '$5000+' THEN 6
    END;