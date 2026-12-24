-- ============================================================
-- SQL Views, String Functions, LIMIT/TOP & Freelancing Scenario
-- Database: demo | Version: v3
-- ============================================================

-- 1. Create and select the database
CREATE DATABASE IF NOT EXISTS demo;
USE demo;

-- 2. Create the base table 'company'
-- (Includes 'branch' for CONCAT and 'employees' for Avg_company)
DROP TABLE IF EXISTS company;
CREATE TABLE company (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    branch VARCHAR(100),
    department VARCHAR(100),
    employee_name VARCHAR(100) NOT NULL,
    role VARCHAR(100),
    salary DECIMAL(10, 2),
    employees INT,
    city VARCHAR(100),
    hire_date DATE
);

-- 3. Insert sample records into 'company'
INSERT INTO company (name, branch, department, employee_name, role, salary, employees, city, hire_date) VALUES
('google', 'USA', 'Engineering', 'Alice Johnson', 'Software Engineer', 145000.00, 180, 'Mountain View', '2023-03-15'),
('google', 'UK', 'Cloud', 'Bob Smith', 'Site Reliability Engineer', 152000.00, 180, 'Seattle', '2022-07-01'),
('google', 'Canada', 'Marketing', 'Clara Davis', 'Product Marketing Manager', 120000.00, 180, 'New York', '2024-01-10'),
('microsoft', 'USA', 'Engineering', 'David Lee', 'Senior Developer', 148000.00, 220, 'Redmond', '2021-11-20'),
('amazon', 'Germany', 'AWS', 'Emma Wilson', 'Solutions Architect', 140000.00, 150, 'Austin', '2023-06-05'),
('qaclickacademy', 'India', 'QA Automation', 'Rahul Shetty', 'Lead Instructor', 135000.00, 50, 'Hyderabad', '2020-05-10');

-- ============================================================
-- 4. Views Examples (From previous screenshots)
-- ============================================================

-- View 1: google_info
DROP VIEW IF EXISTS google_info;
CREATE VIEW google_info AS
SELECT * FROM company WHERE name = 'google';

SELECT * FROM google_info;

-- View 2: Avg_company
-- Shows companies whose 'employees' count is above the average
DROP VIEW IF EXISTS Avg_company;
CREATE VIEW Avg_company AS
SELECT name, employees
FROM company
GROUP BY name, employees
HAVING employees > (SELECT AVG(employees) FROM company);

SELECT * FROM Avg_company;

-- ============================================================
-- 5. String Functions (From screenshots)
-- ============================================================

-- 5.1 CONCAT: Combine two or more columns into one string
SELECT CONCAT(name, ' - ', branch) AS Branches FROM company;
-- Exact version from screenshot (without separator):
SELECT CONCAT(name, branch) AS Branches FROM company;

-- 5.2 SUBSTR: Extract a substring from a string
-- SUBSTR(string, start_position, length)
-- Starting from position 7 to the end:
SELECT SUBSTR(name, 7) AS SubName FROM company WHERE name = 'qaclickacademy';
-- Starting from position 2, take 3 characters -> returns 'acl':
SELECT SUBSTR(name, 2, 3) AS SubName FROM company WHERE name = 'qaclickacademy';

-- 5.3 REPLACE: Replace occurrences of a substring with another
-- Replaces 'aca' with 'd' in 'qaclickacademy' -> returns 'qaclickddemy'
SELECT REPLACE(name, 'aca', 'd') AS ReplacedName FROM company WHERE name = 'qaclickacademy';

-- 5.4 LENGTH: Return the length (number of bytes/characters) of a string
-- For 'google' -> returns 6
SELECT LENGTH(name) AS NameLength FROM company WHERE name = 'google';

-- 5.5 TRIM: Remove leading and trailing spaces from a string
-- Returns 'king' without the spaces on both sides
SELECT TRIM(' king ') AS TrimmedText;

-- ============================================================
-- 6. LIMIT (MySQL) vs TOP (Microsoft SQL Server)
-- ============================================================
-- IMPORTANT NOTE:
-- - 'TOP' is specific to Microsoft SQL Server (T-SQL), NOT MySQL!
--   Example in MS SQL Server:
--     SELECT TOP 3 name FROM company;
--
-- - In MySQL (and PostgreSQL / SQLite), use 'LIMIT' instead:
SELECT name FROM company LIMIT 3;

-- With OFFSET (skip first 2 rows, return next 3):
SELECT name, branch FROM company LIMIT 3 OFFSET 2;

-- ============================================================
-- 7. Real-World Freelancing Project Scenario (Using LENGTH)
-- ============================================================
/*
  SCENARIO DOCUMENTATION:
  -----------------------
  In a freelancing project, the client requested a validation check on
  transaction amounts: if a transaction value exceeds 1 million (or specifically,
  if the number exceeds 10 digits), stop the transaction, revert it, and put it on hold.

  SOLUTION:
  ---------
  Use the LENGTH() function on the transaction number/amount to check how many
  digits it contains. If LENGTH(transaction_number) > 10, flag it as 'ON HOLD'.
*/

DROP TABLE IF EXISTS transactions;
CREATE TABLE transactions (
    txn_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_number VARCHAR(30) NOT NULL,
    amount DECIMAL(18, 2) NOT NULL,
    status VARCHAR(20) DEFAULT 'APPROVED'
);

-- Insert sample transactions (one normal, one exceeding 10 digits)
INSERT INTO transactions (transaction_number, amount, status) VALUES
('123456', 50000.00, 'APPROVED'),
('987654321', 250000.00, 'APPROVED'),
('12345678901', 1500000.00, 'APPROVED'),
('555555555555', 2000000.00, 'APPROVED');

-- Check transaction lengths and identify transactions to put ON HOLD
SELECT 
    txn_id,
    transaction_number,
    amount,
    LENGTH(transaction_number) AS digit_count,
    CASE 
        WHEN LENGTH(transaction_number) > 10 THEN 'ON HOLD (Exceeds 10 digits)'
        ELSE 'APPROVED'
    END AS validation_status
FROM transactions;

-- Update status to 'ON HOLD' for transactions exceeding 10 digits
-- (Using SAFE_UPDATE-friendly condition on txn_id or disabling safe updates temporarily)
SET SQL_SAFE_UPDATES = 0;
UPDATE transactions
SET status = 'ON HOLD'
WHERE LENGTH(transaction_number) > 10;
SET SQL_SAFE_UPDATES = 1;

-- Verify final table state
SELECT * FROM transactions;