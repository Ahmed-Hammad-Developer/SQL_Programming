-- ============================================================
-- SQL Practice: BOOK_INFORMATION Table & 10 Quiz Questions
-- Database: demo | File: book_information_quiz.sql
-- ============================================================

CREATE DATABASE IF NOT EXISTS demo;
USE demo;

-- ------------------------------------------------------------
-- 1. Create the BOOK_INFORMATION table
-- Columns: BOOK_ID, BOOK_TITLE, PRICE
-- ------------------------------------------------------------
DROP TABLE IF EXISTS BOOK_INFORMATION;
CREATE TABLE BOOK_INFORMATION (
    BOOK_ID INT PRIMARY KEY,
    BOOK_TITLE VARCHAR(100) NOT NULL,
    PRICE DECIMAL(10, 2) NOT NULL
);

-- Seed sample rows so every SELECT / UPDATE / DELETE query can be tested
INSERT INTO BOOK_INFORMATION (BOOK_ID, BOOK_TITLE, PRICE) VALUES
(1,  'A BRIEF HISTORY OF SQL', 25.00),
(5,  'ADVANCED DATABASE DESIGN', 35.00),
(10, 'ELEMENTARY SCHOOL GUIDE', 12.00),
(15, 'LEARN MYSQL FAST', 18.00),
(18, 'PYTHON FOR BEGINNERS', 15.00),
(22, 'ALGORITHMS MADE SIMPLE', 20.00);

-- ============================================================
-- 2. Questions, Correct Answers, & Detailed Explanations
-- ============================================================

-- ------------------------------------------------------------
-- Q1: Which SQL statement would you use to select all columns
--     from the BOOK_INFORMATION table?
--   a) SELECT BOOK_ID + PRICE FROM BOOK_INFORMATION;
--   b) SELECT * FROM BOOK_INFORMATION;
--   c) SELECT ALL FROM BOOK_INFORMATION;
--   d) SELECT ALL COLUMNS FROM BOOK_INFORMATION;
--
-- Correct Answer: b) SELECT * FROM BOOK_INFORMATION;
-- Explanation:
--   The asterisk (*) wildcard selects every column in the table.
--   - (a) adds BOOK_ID and PRICE together as a single calculated value.
--   - (c) and (d) are invalid SQL syntax.
-- ------------------------------------------------------------
SELECT * FROM BOOK_INFORMATION;

-- ------------------------------------------------------------
-- Q2: Which SQL statement would you use to select all books
--     that has a price higher than 20?
--   a) SELECT BOOK_ID FROM BOOK_INFORMATION HAVING PRICE > 20;
--   b) SELECT BOOK_ID FROM BOOK_INFORMATION ONLY PRICE > 20;
--   c) SELECT BOOK_ID FROM BOOK_INFORMATION WHERE BOOK_ID > 20;
--   d) SELECT BOOK_ID FROM BOOK_INFORMATION WHERE PRICE > 20;
--
-- Correct Answer: d) SELECT BOOK_ID FROM BOOK_INFORMATION WHERE PRICE > 20;
-- Explanation:
--   The WHERE clause filters individual rows before grouping.
--   - (a) misuses HAVING (meant for filtering aggregated groups, not raw rows).
--   - (b) uses ONLY, which is not a valid SQL filter keyword.
--   - (c) filters on BOOK_ID instead of PRICE.
-- ------------------------------------------------------------
SELECT BOOK_ID FROM BOOK_INFORMATION WHERE PRICE > 20;

-- ------------------------------------------------------------
-- Q3: Which SQL statement would you use to select all books
--     whose title starts with 'A'?
--   a) SELECT BOOK_ID, BOOK_TITLE FROM BOOK_INFORMATION WHERE BOOK_TITLE LIKE 'A';
--   b) SELECT BOOK_ID, BOOK_TITLE FROM BOOK_INFORMATION WHERE BOOK_TITLE IN 'A';
--   c) SELECT BOOK_ID, BOOK_TITLE FROM BOOK_INFORMATION WHERE BOOK_TITLE LIKE 'A%';
--   d) SELECT BOOK_ID, BOOK_TITLE FROM BOOK_INFORMATION WHERE BOOK_TITLE LIKE '%A';
--
-- Correct Answer: c) SELECT BOOK_ID, BOOK_TITLE FROM BOOK_INFORMATION WHERE BOOK_TITLE LIKE 'A%';
-- Explanation:
--   In LIKE patterns, % matches zero or more characters. 'A%' matches any
--   string that begins with 'A'.
--   - (a) only matches a title that is literally 'A'.
--   - (b) misuses IN (which expects a list of values or a subquery).
--   - (d) '%A' matches titles that END with 'A'.
-- ------------------------------------------------------------
SELECT BOOK_ID, BOOK_TITLE FROM BOOK_INFORMATION WHERE BOOK_TITLE LIKE 'A%';

-- ------------------------------------------------------------
-- Q4: Which SQL statement allows you to sort all books by price,
--     from the highest price to lowest price?
--   a) SELECT BOOK_ID, BOOK_TITLE, PRICE FROM BOOK_INFORMATION ORDER BY PRICE DESC;
--   b) SELECT BOOK_ID, BOOK_TITLE, PRICE FROM BOOK_INFORMATION SORT BY PRICE DESC;
--   c) SELECT BOOK_ID, BOOK_TITLE, PRICE FROM BOOK_INFORMATION SORT BY PRICE ASC;
--   d) SELECT BOOK_ID, BOOK_TITLE, PRICE FROM BOOK_INFORMATION ORDER BY PRICE ASC;
--
-- Correct Answer: a) SELECT BOOK_ID, BOOK_TITLE, PRICE FROM BOOK_INFORMATION ORDER BY PRICE DESC;
-- Explanation:
--   SQL uses ORDER BY to sort results, and DESC orders from highest to lowest.
--   - (b) and (c) use SORT BY, which is not standard SQL.
--   - (d) uses ASC, which sorts from lowest to highest.
-- ------------------------------------------------------------
SELECT BOOK_ID, BOOK_TITLE, PRICE FROM BOOK_INFORMATION ORDER BY PRICE DESC;

-- ------------------------------------------------------------
-- Q5: Which SQL statement allows you to insert the following
--     piece of data into BOOK_INFORMATION?
--     BOOK_ID=20, BOOK_TITLE='1KEYDATA SQL TUTORIAL', PRICE=15
--   a) ADD INTO BOOK_INFORMATION WITH (20,'1KEYDATA SQL TUTORIAL',15);
--   b) INSERT INTO BOOK_INFORMATION USING (20,'1KEYDATA SQL TUTORIAL',15);
--   c) INSERT INTO BOOK_INFORMATION VALUES (20,'1KEYDATA SQL TUTORIAL',15);
--   d) ADD INTO BOOK_INFORMATION VALUES (20,'1KEYDATA SQL TUTORIAL',15);
--
-- Correct Answer: c) INSERT INTO BOOK_INFORMATION VALUES (20,'1KEYDATA SQL TUTORIAL',15);
-- Explanation:
--   Standard SQL uses INSERT INTO table_name VALUES (...).
--   - (a) and (d) use ADD INTO (invalid SQL).
--   - (b) uses USING instead of VALUES (invalid for INSERT).
-- ------------------------------------------------------------
INSERT INTO BOOK_INFORMATION VALUES (20, '1KEYDATA SQL TUTORIAL', 15);

-- ------------------------------------------------------------
-- Q6: Which SQL statement lets you remove the table
--     BOOK_INFORMATION from the database?
--   a) DROP BOOK_INFORMATION;
--   b) DELETE TABLE BOOK_INFORMATION;
--   c) TRUNCATE TABLE BOOK_INFORMATION;
--   d) DROP TABLE BOOK_INFORMATION;
--
-- Correct Answer: d) DROP TABLE BOOK_INFORMATION;
-- Explanation:
--   DROP TABLE permanently removes both the table structure and its data.
--   - (a) is missing the TABLE keyword.
--   - (b) DELETE TABLE is invalid syntax.
--   - (c) TRUNCATE TABLE empties all rows but keeps the table structure.
-- ------------------------------------------------------------
-- Commented out so the remaining queries below can still run:
-- DROP TABLE BOOK_INFORMATION;

-- ------------------------------------------------------------
-- Q7: Which SQL statement would you use to delete the row for
--     BOOK_ID=15?
--   a) TRUNCATE TABLE BOOK_INFORMATION WHERE BOOK_ID = 15;
--   b) DELETE FROM BOOK_INFORMATION WHERE BOOK_ID = 15;
--   c) DROP BOOK_INFORMATION WHERE BOOK_ID = 15;
--   d) TRUNCATE BOOK_INFORMATION WHERE BOOK_ID = 15;
--
-- Correct Answer: b) DELETE FROM BOOK_INFORMATION WHERE BOOK_ID = 15;
-- Explanation:
--   DELETE FROM ... WHERE removes specific rows matching the condition.
--   - (a) and (d): TRUNCATE cannot take a WHERE clause; it removes all rows.
--   - (c): DROP cannot take a WHERE clause and removes entire objects.
-- ------------------------------------------------------------
DELETE FROM BOOK_INFORMATION WHERE BOOK_ID = 15;

-- ------------------------------------------------------------
-- Q8: Which SQL statement will you use to change the price for
--     the BOOK titled 'ELEMENTARY SCHOOL GUIDE' to 20?
--   a) UPDATE BOOK_INFORMATION SET PRICE = 20 WHERE BOOK_TITLE = 'ELEMENTARY SCHOOL GUIDE';
--   b) UPDATE TABLE BOOK_INFORMATION SET PRICE = 20 WHERE BOOK_TITLE = 'ELEMENTARY SCHOOL GUIDE';
--   c) UPDATE BOOK_INFORMATION CHANGE PRICE = 20 WHERE BOOK_TITLE = 'ELEMENTARY SCHOOL GUIDE';
--   d) UPDATE TABLE BOOK_INFORMATION SET PRICE = 20 WHERE BOOK_ID = 'ELEMENTARY SCHOOL GUIDE';
--
-- Correct Answer: a) UPDATE BOOK_INFORMATION SET PRICE = 20 WHERE BOOK_TITLE = 'ELEMENTARY SCHOOL GUIDE';
-- Explanation:
--   Standard syntax is UPDATE table_name SET column = value WHERE condition.
--   - (b) and (d) incorrectly include the TABLE keyword after UPDATE.
--   - (c) uses CHANGE instead of SET.
--   - (d) also filters BOOK_ID instead of BOOK_TITLE.
-- ------------------------------------------------------------
UPDATE BOOK_INFORMATION
SET PRICE = 20
WHERE BOOK_TITLE = 'ELEMENTARY SCHOOL GUIDE';

-- ------------------------------------------------------------
-- Q9: Which SQL statement allows you to find the highest price
--     from the table BOOK_INFORMATION?
--   a) SELECT BOOK_ID, BOOK_TITLE, MAX(PRICE) FROM BOOK_INFORMATION;
--   b) SELECT MAX(PRICE) FROM BOOK_INFORMATION;
--   c) SELECT MAXIMUM(PRICE) FROM BOOK_INFORMATION;
--   d) SELECT PRICE FROM BOOK_INFORMATION ORDER BY PRICE DESC;
--
-- Correct Answer: b) SELECT MAX(PRICE) FROM BOOK_INFORMATION;
-- Explanation:
--   MAX() is the standard aggregate function that returns the highest value.
--   - (a) mixes non-aggregated columns with MAX() without GROUP BY (fails
--     under ONLY_FULL_GROUP_BY in modern SQL).
--   - (c) MAXIMUM() is not a valid SQL function.
--   - (d) returns ALL prices sorted descending, not just the highest one
--     (it would need LIMIT 1 in MySQL).
-- ------------------------------------------------------------
SELECT MAX(PRICE) FROM BOOK_INFORMATION;

-- ------------------------------------------------------------
-- Q10: Which SQL statement allows you to find all books priced
--      between 15 and 20?
--   a) SELECT BOOK_ID, BOOK_TITLE, PRICE FROM BOOK_INFORMATION WHERE PRICE IS BETWEEN 15 AND 20;
--   b) SELECT BOOK_ID, BOOK_TITLE, PRICE FROM BOOK_INFORMATION HAVING PRICE IS BETWEEN 15 AND 20;
--   c) SELECT BOOK_ID, BOOK_TITLE, PRICE FROM BOOK_INFORMATION WHERE PRICE BETWEEN 15 AND 20;
--   d) SELECT BOOK_ID, BOOK_TITLE, PRICE FROM BOOK_INFORMATION HAVING PRICE BETWEEN 15 AND 20;
--
-- Correct Answer: c) SELECT BOOK_ID, BOOK_TITLE, PRICE FROM BOOK_INFORMATION WHERE PRICE BETWEEN 15 AND 20;
-- Explanation:
--   BETWEEN is inclusive of both endpoints (15 and 20) and does NOT use IS.
--   - (a) and (b) incorrectly write IS BETWEEN.
--   - (b) and (d) misuse HAVING instead of WHERE for row-level filtering.
-- ------------------------------------------------------------
SELECT BOOK_ID, BOOK_TITLE, PRICE
FROM BOOK_INFORMATION
WHERE PRICE BETWEEN 15 AND 20;