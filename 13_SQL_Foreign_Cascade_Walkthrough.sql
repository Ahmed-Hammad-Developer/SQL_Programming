-- ============================================================
-- Detailed Walkthrough: PRIMARY KEY, FOREIGN KEY & ON DELETE CASCADE
-- Database: demo | File: sql_fk_cascade_walkthrough.sql
-- ============================================================

CREATE DATABASE IF NOT EXISTS demo;
USE demo;

-- Clean start (drop child tables before parent tables)
DROP TABLE IF EXISTS OrdersDetails2;
DROP TABLE IF EXISTS OrdersDetails;
DROP TABLE IF EXISTS CustomersDetails2;
DROP TABLE IF EXISTS CustomersDetails;

-- ------------------------------------------------------------
-- 1. Parent Tables (PRIMARY KEY)
-- Note: `int(50)` is kept for reference from your snippet, though
--       plain `INT` is standard in modern MySQL.
-- ------------------------------------------------------------
CREATE TABLE CustomersDetails (
    customerId INT,
    address VARCHAR(50),
    zipcode VARCHAR(50),
    PRIMARY KEY (customerId)
);

CREATE TABLE CustomersDetails2 (
    customerId INT,
    address VARCHAR(50),
    zipcode VARCHAR(50),
    PRIMARY KEY (customerId)
);

-- ------------------------------------------------------------
-- 2. Child Tables (FOREIGN KEY)
-- ------------------------------------------------------------

-- OrdersDetails2 has ON DELETE CASCADE -> deleting a parent row
-- in CustomersDetails2 automatically deletes matching orders here.
CREATE TABLE OrdersDetails2 (
    orderId INT,
    customerId INT,
    Amount INT,
    `date` VARCHAR(50),
    PRIMARY KEY (orderId),
    FOREIGN KEY (customerId) REFERENCES CustomersDetails2(customerId)
        ON DELETE CASCADE
);

-- OrdersDetails has NO ON DELETE clause -> defaults to RESTRICT
-- (blocks deleting a customer in CustomersDetails who still has orders).
CREATE TABLE OrdersDetails (
    orderId INT,
    customerId INT,
    Amount INT,
    `date` VARCHAR(50),
    PRIMARY KEY (orderId),
    FOREIGN KEY (customerId) REFERENCES CustomersDetails(customerId)
);

-- ------------------------------------------------------------
-- 3. Note on: DROP TABLE OrdersDetails2;
-- In your snippet, dropping OrdersDetails2 happens right after
-- creation, which removes the table and its FK before any data
-- is inserted. Kept commented below so the rest of the script
-- can demonstrate ON DELETE CASCADE.
-- ------------------------------------------------------------
-- DROP TABLE OrdersDetails2;

-- ------------------------------------------------------------
-- 4. INSERTs (Parent first, then Child)
-- ------------------------------------------------------------
INSERT INTO CustomersDetails VALUES (1234567, 'bangalore', 9999);
INSERT INTO CustomersDetails2 VALUES (123456, 'bangalore', 9999);

-- Succeeds: 123456 exists in CustomersDetails2
INSERT INTO OrdersDetails2 VALUES (87353, 123456, 999, 'jan');

-- Succeeds: 1234567 exists in CustomersDetails
INSERT INTO OrdersDetails VALUES (8735365, 1234567, 999, 'jan');

SELECT * FROM CustomersDetails2;
SELECT * FROM OrdersDetails;
SELECT * FROM OrdersDetails2;

-- ------------------------------------------------------------
-- 5. DELETEs & What Actually Happens
-- ------------------------------------------------------------

-- (a) Succeeds (0 rows affected): customerId 12345 does not exist
--     in CustomersDetails (the inserted ID is 1234567).
DELETE FROM CustomersDetails WHERE customerId = 12345;

-- (b) Succeeds (0 rows affected): customerId 123456 is in
--     CustomersDetails2, NOT in CustomersDetails.
DELETE FROM CustomersDetails WHERE customerId = 123456;

-- (c) Succeeds (0 rows affected): OrdersDetails references
--     CustomersDetails (ID 1234567), so 123456 is not present here.
DELETE FROM OrdersDetails WHERE customerId = 123456;

-- (d) Blocked by RESTRICT (Error 1451) if uncommented, because
--     order 8735365 in OrdersDetails references 1234567:
-- DELETE FROM CustomersDetails WHERE customerId = 1234567;

-- (e) Demonstrates ON DELETE CASCADE: deleting 123456 from
--     CustomersDetails2 automatically deletes order 87353 from
--     OrdersDetails2.
DELETE FROM CustomersDetails2 WHERE customerId = 123456;

SELECT * FROM CustomersDetails2; -- Empty
SELECT * FROM OrdersDetails2;    -- Also empty due to CASCADE