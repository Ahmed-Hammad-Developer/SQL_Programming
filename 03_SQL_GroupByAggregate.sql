-- ============================================================================
-- 1. DATABASE & TABLE SETUP (Safe Reset)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS qadbt;
USE qadbt;

DROP TABLE IF EXISTS Transactions;

-- Note on the screenshot DDL:
--   Screenshot has: Day int(50), Amount int(50)
--   In modern MySQL (8.0+), integer display widths like INT(50) are deprecated
--   or discouraged; INT is cleaner and stores the exact same integer range.
CREATE TABLE Transactions (
    Month  VARCHAR(50),
    Day    INT,
    Amount INT,
    branch VARCHAR(50)
);

-- Insert the 10 rows from the spreadsheet
INSERT INTO Transactions (Month, Day, Amount, branch) VALUES
    ('feb',   13,    124, 'bangalore'),
    ('feb',   17,  20400, 'chicago'),
    ('feb',  212,    320, 'sydney'),     -- Data-quality note: Day=212 is likely a QA test/typo
    ('mar',   22,   9600, 'bangalore'),
    ('mar',   16,   5200, 'chicago'),
    ('april', 12,     23, 'sydney'),
    ('Jan',   13,    666, 'bangalore'),  -- Case note: 'Jan' vs lowercase 'feb'/'mar'/'april'
    ('may',    2,   3111, 'sydney'),
    ('may',    1,  99999, 'paris'),
    ('Jan',   12,   2000, 'paris');

-- Quick sanity check of raw data
SELECT * FROM Transactions;


-- ============================================================================
-- 2. GROUP BY & AGGREGATE QUERIES (Matching the Screenshot Prompts)
-- ============================================================================

-- Q1: Get Total Sum of amount generated for each month
-- SUM() adds Amount within each Month bucket.
SELECT Month, SUM(Amount) AS total_amount
FROM Transactions
GROUP BY Month;

-- Q2: Get Maximum Amount generated for each month
-- MAX() returns the largest single transaction in each Month.
SELECT Month, MAX(Amount) AS max_amount
FROM Transactions
GROUP BY Month;

-- Q3: Get Minimum Amount generated for each month
-- MIN() returns the smallest single transaction in each Month.
SELECT Month, MIN(Amount) AS min_amount
FROM Transactions
GROUP BY Month;

SELECT Month,branch, MIN(Amount) AS min_amount_per_branch
FROM Transactions
GROUP BY branch;

-- Q4: Get Average Amount generated for each month
-- AVG() calculates the arithmetic mean of Amount per Month.
SELECT Month, AVG(Amount) AS avg_amount
FROM Transactions
GROUP BY Month;

select count(*),Month from Transactions group by Month; 

-- Q5: No of Transactions occurred for each month
-- COUNT(*) counts all rows in each group (including NULLs).
-- COUNT(Amount) counts only non-NULL Amount values.
SELECT Month, COUNT(*) AS transaction_count
FROM Transactions
GROUP BY Month;

-- Q6: Get the Transactions which occurred less than 2 for any month
-- HAVING filters *after* GROUP BY + aggregation (cannot use WHERE on COUNT(*)).
-- condition on table use Where 
-- condition on group by result , use having after group by 

SELECT Month, COUNT(*) AS transaction_count
FROM Transactions
GROUP BY Month
HAVING COUNT(*) < 2;

-- Q7: Get Total (overall grand total across the entire table)
-- No GROUP BY collapses all 10 rows into 1 summary row.
SELECT SUM(Amount) AS grand_total
FROM Transactions;

-- Q8: "Ge the month is amount is less than 1000 for above condition"
-- Interpretation A (Row-level filter BEFORE grouping):
--   Keep only individual transactions where Amount < 1000, then group by Month.
SELECT Month, SUM(Amount) AS total_small_tx_amount, COUNT(*) AS tx_count
FROM Transactions
WHERE Amount < 1000
GROUP BY Month;

-- Interpretation B (Group-level filter AFTER grouping, if "above condition" = total):
--   Months whose *total* summed Amount is < 1000.
SELECT Month, SUM(Amount) AS total_amount
FROM Transactions
GROUP BY Month
HAVING SUM(Amount) < 1000;

-- Q9: Which branch have more than total sum of 4000 Bucks in Feb
-- WHERE filters to 'feb' first; GROUP BY aggregates per branch;
-- HAVING filters groups whose summed Amount > 4000.
SELECT branch, SUM(Amount) AS feb_total_amount
FROM Transactions
WHERE LOWER(Month) = 'feb'
GROUP BY branch
HAVING SUM(Amount) > 4000;

-- Q10: Total sum of amount generated for each month, ONLY in Bangalore or Chicago branches.
-- Execution order:
--   1. WHERE branch IN ('bangalore', 'chicago') filters out rows from sydney/paris BEFORE grouping.
--   2. GROUP BY Month buckets the remaining rows by month.
--   3. SUM(Amount) calculates the total per month.
SELECT
    Month,
    SUM(Amount) AS total_amount
FROM Transactions
WHERE LOWER(branch) IN ('bangalore', 'chicago')
GROUP BY Month;

-- Q10 (using OR): Total sum of amount generated for each month,
-- ONLY in Bangalore or Chicago branches.
-- Execution order:
--   1. WHERE filters rows BEFORE grouping.
--   2. Parentheses around OR ensure both branches are included before AND/GROUP BY logic.
--   3. GROUP BY Month buckets the remaining rows, and SUM(Amount) totals each month.
-- SELECT
--     Month,
--     SUM(Amount) AS total_amount
-- FROM Transactions
-- WHERE LOWER(branch) = 'bangalore' OR LOWER(branch) = 'chicago'
-- GROUP BY Month;

-- Interview tip: OR is good for 2–3 conditions, while IN is usually cleaner and easier to maintain when checking a longer list on the same column.
-- Always wrap OR in parentheses if you combine it with AND

-- Q11: Get the month whose combined sale amount across 'sydney' and 'paris'
-- branches is less than 1000.
-- Execution order:
--   1. WHERE keeps only rows from sydney or paris (BEFORE grouping).
--   2. GROUP BY Month combines both branches' amounts per month.
--   3. HAVING SUM(Amount) < 1000 filters the aggregated totals (AFTER grouping).
SELECT
    Month,
    SUM(Amount) AS combined_total_amount
FROM Transactions
WHERE LOWER(branch) = 'sydney' OR LOWER(branch) = 'paris'
GROUP BY Month
HAVING SUM(Amount) < 1000;