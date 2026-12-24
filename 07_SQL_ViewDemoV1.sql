-- ============================================================
-- SQL Views Demonstration Script (Based on demo.company)
-- ============================================================

-- 1. Create and select the database
CREATE DATABASE IF NOT EXISTS demo;
USE demo;

-- 2. Create the base table 'company'
DROP TABLE IF EXISTS company;
CREATE TABLE company (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    department VARCHAR(100),  
    employee_name VARCHAR(100) NOT NULL,
    role VARCHAR(100),
    salary DECIMAL(10, 2),
    city VARCHAR(100),
    hire_date DATE
);

-- 3. Insert sample records into 'company'
INSERT INTO company (name, department, employee_name, role, salary, city, hire_date) VALUES
('google', 'Engineering', 'Alice Johnson', 'Software Engineer', 145000.00, 'Mountain View', '2023-03-15'),
('google', 'Cloud', 'Bob Smith', 'Site Reliability Engineer', 152000.00, 'Seattle', '2022-07-01'),
('google', 'Marketing', 'Clara Davis', 'Product Marketing Manager', 120000.00, 'New York', '2024-01-10'),
('microsoft', 'Engineering', 'David Lee', 'Senior Developer', 148000.00, 'Redmond', '2021-11-20'),
('amazon', 'AWS', 'Emma Wilson', 'Solutions Architect', 140000.00, 'Austin', '2023-06-05'),
('google', 'AI Research', 'Frank Miller', 'Research Scientist', 175000.00, 'Mountain View', '2022-09-12');

-- ============================================================
-- 4. View from the picture: google_info
-- ============================================================
DROP VIEW IF EXISTS google_info;
CREATE VIEW google_info AS
SELECT * FROM company WHERE name = 'google';

-- Query the view just like a regular table
SELECT * FROM google_info;

-- ============================================================
-- 5. Practical Scenario Views
-- ============================================================

-- Scenario A: Data Security (Hiding sensitive columns like salary)
DROP VIEW IF EXISTS google_public_directory;
CREATE VIEW google_public_directory AS
SELECT id, name, department, employee_name, role, city
FROM company
WHERE name = 'google';

SELECT * FROM google_public_directory;

-- Scenario B: Simplified Reporting (Pre-aggregated summary)
DROP VIEW IF EXISTS company_salary_summary;
CREATE VIEW company_salary_summary AS
SELECT 
    name AS company_name,
    COUNT(*) AS total_employees,
    ROUND(AVG(salary), 2) AS avg_salary,
    SUM(salary) AS total_payroll
FROM company
GROUP BY name;

SELECT * FROM company_salary_summary;

-- Scenario C: Enforcing Data Integrity with WITH CHECK OPTION
-- Ensures any INSERT/UPDATE through this view keeps name = 'google'
DROP VIEW IF EXISTS google_hr_view;
CREATE VIEW google_hr_view AS
SELECT id, name, department, employee_name, role, salary, city, hire_date
FROM company
WHERE name = 'google'
WITH CHECK OPTION;

-- This works:
INSERT INTO google_hr_view (name, department, employee_name, role, salary, city, hire_date)
VALUES ('google', 'Engineering', 'Grace Kim', 'Data Engineer', 138000.00, 'Sunnyvale', '2025-02-01');

-- This would fail because of WITH CHECK OPTION:
-- INSERT INTO google_hr_view (name, department, employee_name, role, salary, city, hire_date)
-- VALUES ('apple', 'Design', 'Henry Adams', 'UI Designer', 130000.00, 'Cupertino', '2025-02-01');

-- Verify the new row appears in both the view and the base table
SELECT * FROM google_info;
SELECT * FROM company;