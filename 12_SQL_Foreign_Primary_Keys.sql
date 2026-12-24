-- ============================================================
-- SQL PRIMARY KEY & FOREIGN KEY (Referential Integrity)
-- Database: demo | File: sql_foreign_key_primary_key_demo_en.sql
-- Based on image: CustomerDetails & OrdersDetails
-- ============================================================

CREATE DATABASE IF NOT EXISTS demo;
USE demo;

-- ============================================================
-- 1. Core Concepts (PRIMARY KEY & FOREIGN KEY)
-- ============================================================
/*
  1) PRIMARY KEY:
     - A column (or set of columns) that uniquely identifies each row in a table.
     - Automatically combines NOT NULL and UNIQUE.
     - Cannot contain duplicate values or NULLs.
     - A table can have only ONE PRIMARY KEY.

  2) FOREIGN KEY:
     - A column in a child table that references the PRIMARY KEY (or UNIQUE key)
       of a parent table.
     - Enforces referential integrity, preventing orphan records in the child
       table that do not match an existing parent row.

  Image example:
     - Parent table: `CustomerDetails` with PRIMARY KEY `customerId`.
     - Child table: `OrdersDetails` with PRIMARY KEY `orderId` and FOREIGN KEY
       `customerId` referencing `CustomerDetails(customerId)`.
*/

-- Drop child table before parent table to avoid FK errors on re-run
DROP TABLE IF EXISTS OrdersDetails;
DROP TABLE IF EXISTS CustomerDetails;

-- Parent table: CustomerDetails
CREATE TABLE CustomerDetails (
    customerId INT NOT NULL,
    address VARCHAR(100),
    zipcode VARCHAR(20),
    PRIMARY KEY (customerId)
);

-- Child table: OrdersDetails
-- Default FOREIGN KEY behavior is RESTRICT (or NO ACTION)
CREATE TABLE OrdersDetails (
    orderId INT NOT NULL,
    customerId INT NOT NULL,
    Amount DECIMAL(10, 2),
    order_date VARCHAR(20),
    PRIMARY KEY (orderId),
    CONSTRAINT fk_customer_order
        FOREIGN KEY (customerId) REFERENCES CustomerDetails(customerId)
        -- ON DELETE RESTRICT -- Default: blocks deleting a customer with orders
        -- ON UPDATE RESTRICT
);

-- ============================================================
-- 2. INSERT Scenarios in CustomerDetails & OrdersDetails
-- ============================================================

-- First: Insert customers into the parent table (CustomerDetails)
INSERT INTO CustomerDetails (customerId, address, zipcode) VALUES
(21345, 'bangalore', '12345'),
(213456, 'cairo', '11511');

-- Second: Insert orders into the child table (OrdersDetails)

-- [Scenario 1 - Succeeds]:
-- Customer 21345 exists in CustomerDetails.
INSERT INTO OrdersDetails (orderId, customerId, Amount, order_date)
VALUES (321, 21345, 100.00, '26-Jan');

-- [Scenario 2 - Succeeds]:
-- Customer 213456 exists in CustomerDetails.
INSERT INTO OrdersDetails (orderId, customerId, Amount, order_date)
VALUES (756756, 213456, 250.00, '27-Jan');

-- [Scenario 3 - Fails (commented out so the script runs cleanly)]:
-- Order 1234 references customerId 123445, which does not exist in CustomerDetails.
-- Error Code: 1452. Cannot add or update a child row: a foreign key constraint fails
--
-- INSERT INTO OrdersDetails (orderId, customerId, Amount, order_date)
-- VALUES (1234, 123445, 150.00, '28-Jan');

-- [Scenario 4 - Key rule]:
-- Foreign keys can repeat in the child table (One-to-Many relationship):
-- customer 21345 can place multiple orders.
INSERT INTO OrdersDetails (orderId, customerId, Amount, order_date)
VALUES (999, 21345, 500.00, '29-Jan');

SELECT * FROM CustomerDetails;
SELECT * FROM OrdersDetails;

-- ============================================================
-- 3. DELETE Scenarios from CustomerDetails
-- ============================================================
/*
  What happens when deleting a parent row from CustomerDetails depends on
  the FOREIGN KEY delete action:

  1) ON DELETE RESTRICT (or NO ACTION) [Default]:
     - Blocks deleting a customer who still has rows in OrdersDetails.
     - Example (commented out; triggers Error 1451):
       DELETE FROM CustomerDetails WHERE customerId = 21345;
       Error Code: 1451. Cannot delete or update a parent row: a foreign key constraint fails

     - Safe deletion order under RESTRICT:
       DELETE FROM OrdersDetails WHERE customerId = 21345;
       DELETE FROM CustomerDetails WHERE customerId = 21345;

  2) ON DELETE CASCADE:
     - Automatically deletes all matching child rows in OrdersDetails when
       the parent row in CustomerDetails is deleted.

  3) ON DELETE SET NULL:
     - Keeps the child rows in OrdersDetails and sets their customerId to NULL
       (requires the FK column to allow NULLs, i.e., not NOT NULL).
*/

-- Practical example: ON DELETE CASCADE
DROP TABLE IF EXISTS Orders_Cascade_Demo;
DROP TABLE IF EXISTS Customers_Cascade_Demo;

CREATE TABLE Customers_Cascade_Demo (
    customerId INT PRIMARY KEY,
    address VARCHAR(100)
);

CREATE TABLE Orders_Cascade_Demo (
    orderId INT PRIMARY KEY,
    customerId INT,
    Amount DECIMAL(10, 2),
    FOREIGN KEY (customerId) REFERENCES Customers_Cascade_Demo(customerId)
        ON DELETE CASCADE
);

INSERT INTO Customers_Cascade_Demo VALUES (10, 'Giza');
INSERT INTO Orders_Cascade_Demo VALUES (501, 10, 300.00), (502, 10, 150.00);

-- Deleting customer 10 automatically deletes orders 501 and 502
DELETE FROM Customers_Cascade_Demo WHERE customerId = 10;

SELECT * FROM Customers_Cascade_Demo; -- Empty
SELECT * FROM Orders_Cascade_Demo;    -- Also empty due to ON DELETE CASCADE

-- ============================================================
-- 4. Common Interview Questions & Answers
-- ============================================================
/*
  Q1: What is the difference between a PRIMARY KEY and a FOREIGN KEY?
      A: A PRIMARY KEY uniquely identifies each row in its own table and cannot
         be NULL or duplicated. A FOREIGN KEY links two tables by referencing a
         PRIMARY KEY (or UNIQUE key) in another table; it can repeat and may
         allow NULLs unless constrained with NOT NULL.

  Q2: Why does inserting an order into OrdersDetails fail for a missing customerId?
      A: Referential integrity prevents child rows from referencing non-existent
         parent records.

  Q3: What happens if you delete a parent row from CustomerDetails that has child rows?
      A: With RESTRICT (default), the delete fails (Error 1451). With ON DELETE
         CASCADE, matching child rows are deleted automatically. With ON DELETE
         SET NULL, child FK values become NULL (if nullable).

  Q4: Can a table have more than one FOREIGN KEY?
      A: Yes, a table can have multiple FOREIGN KEYs, but only one PRIMARY KEY.

  Q5: Can a FOREIGN KEY be NULL or duplicated?
      A: Yes. Duplicates are normal (One-to-Many relationships), and NULLs are
         allowed unless the column is defined as NOT NULL.

  Q6: Why can't you DROP CustomerDetails before OrdersDetails?
      A: Because OrdersDetails has a foreign key referencing CustomerDetails;
         dropping the parent first would break referential integrity.

  Q7: What is the difference between ON DELETE CASCADE and ON DELETE SET NULL?
      A: CASCADE removes dependent child rows; SET NULL retains the child rows
         and clears the foreign key column to NULL (when nullable).
*/


-- ============================================================
-- Rule: Before buying anything (OrdersDetails), the buyer must
--       already exist as a member (Members).
-- ============================================================

DROP TABLE IF EXISTS OrdersDetails;
DROP TABLE IF EXISTS Members;

-- Parent table: Members (member_id is the Primary Key)
CREATE TABLE Members (
    member_id INT NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    joined_date DATE NOT NULL,
    PRIMARY KEY (member_id)
);

-- Child table: OrdersDetails (member_id is a Foreign Key -> Members.member_id)
CREATE TABLE OrdersDetails (
    order_id INT NOT NULL,
    member_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    order_date DATE NOT NULL,
    PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_member
        FOREIGN KEY (member_id) REFERENCES Members(member_id)
        ON DELETE RESTRICT
);

-- 1. Register members first
INSERT INTO Members (member_id, full_name, joined_date) VALUES
(101, 'Ahmed', '2026-01-10'),
(102, 'Sara',  '2026-02-15');

-- 2. Valid purchase: member 101 exists in Members -> SUCCEEDS
INSERT INTO OrdersDetails (order_id, member_id, amount, order_date)
VALUES (5001, 101, 75.00, '2026-03-01');

-- 3. Invalid purchase: member 999 is NOT a member -> FAILS (Error 1452)
-- INSERT INTO OrdersDetails (order_id, member_id, amount, order_date)
-- VALUES (5002, 999, 120.00, '2026-03-02');