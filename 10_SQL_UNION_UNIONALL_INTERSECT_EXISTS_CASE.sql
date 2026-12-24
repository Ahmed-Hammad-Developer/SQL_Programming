-- ============================================================
-- SQL Set Operators & Conditional Logic Documentation Script (v4)
-- Topics: UNION, UNION ALL, INTERSECT, EXISTS, CASE
-- Based on tables: College, Results, & Marks (updated from note)
-- ============================================================

-- 1. Select the database
CREATE DATABASE IF NOT EXISTS demo;
USE demo;

-- 2. Create the 'College' table
DROP TABLE IF EXISTS College;
CREATE TABLE College (
    id INT,
    name VARCHAR(50)
);

-- Insert exact data from the screenshot into 'College'
INSERT INTO College (id, name) VALUES
(53, 'tim'),
(643, 'ben'),
(223, 'tam'),
(574, 'sam'),
(422, 'ram'),
(983, 'Joe'),
(5399, 'ten'),
(5399, 'ten'),
(574, NULL),
(5399, 'ten');

-- 3. Create the 'Results' table
DROP TABLE IF EXISTS Results;
CREATE TABLE Results (
    id INT,
    name VARCHAR(50)
);

-- Insert exact data from the screenshot into 'Results'
INSERT INTO Results (id, name) VALUES
(9893, 'tina'),
(53, 'tim'),
(24, 'Harsh'),
(223, 'tam'),
(575459, 'sam'),
(887, 'Jack'),
(5444, 'ten'),
(98003, 'Joepp');

-- 3b. Create & seed the 'Marks' table (updated with exact rows from note image)
-- Note: In MySQL, INT(50) is deprecated/ignored for display width; INT is standard.
DROP TABLE IF EXISTS Marks;
CREATE TABLE Marks (
    score INT,
    name VARCHAR(50)
);

INSERT INTO Marks (score, name) VALUES
(45, 'tina'),
(23, 'tim'),
(64, 'Harsh'),
(65, 'tam'),
(98, 'sam'),
(34, 'Jack');

-- Verify base tables
SELECT * FROM College;
SELECT * FROM Results;
SELECT * FROM Marks;

-- ============================================================
-- 4. UNION
-- Purpose: Combines the result sets of two SELECT statements
--          and REMOVES duplicate rows.
-- Rules:   Same number of columns, compatible data types.
-- ============================================================
SELECT id, name FROM College
UNION
SELECT id, name FROM Results;
-- Note: (53, 'tim'), (223, 'tam'), and duplicate (5399, 'ten')
--       appear only ONCE in the final output.

-- ============================================================
-- 5. UNION ALL
-- Purpose: Combines the result sets of two SELECT statements
--          and KEEPS all duplicate rows.
-- Note:    Faster than UNION because it skips deduplication.
-- ============================================================
SELECT id, name FROM College
UNION ALL
SELECT id, name FROM Results;
-- Note: Total rows = 10 (from College) + 8 (from Results) = 18 rows.

-- ============================================================
-- 6. INTERSECT
-- Purpose: Returns only the rows that exist in BOTH queries.
-- MySQL Note: Supported natively in MySQL 8.0.31+.
--             Commented out below so MySQL Workbench's parser
--             and older MySQL versions run the script cleanly.
-- ============================================================
-- SELECT id, name FROM College
-- INTERSECT
-- SELECT id, name FROM Results;
-- Expected Output: (53, 'tim') and (223, 'tam')

-- Alternative for all MySQL versions (including < 8.0.31):
SELECT DISTINCT c.id, c.name
FROM College c
INNER JOIN Results r
    ON c.id = r.id AND c.name = r.name;
-- Expected Output: (53, 'tim') and (223, 'tam')

-- OR using WHERE IN (note: NULL pairs may not match reliably in IN):
-- SELECT DISTINCT id, name
-- FROM College
-- WHERE (id, name) IN (SELECT id, name FROM Results);

-- ============================================================
-- 7. EXISTS
-- Purpose: Tests whether a subquery returns at least one row.
--          Returns TRUE if one or more rows match, else FALSE.
-- ============================================================
-- Find students in 'College' whose exact (id, name) also exists in 'Results'
SELECT c.id, c.name
FROM College c
WHERE EXISTS (
    SELECT 1
    FROM Results r
    WHERE r.id = c.id AND r.name = c.name
);

-- Non-correlated EXISTS check: subquery returns 0 rows -> FALSE -> returns 0 rows
SELECT *
FROM College
WHERE EXISTS (
    SELECT 1
    FROM College
    WHERE name = 'Ramfdsfd'
);

-- ============================================================
-- 8. CASE
-- Purpose: Conditional IF-THEN-ELSE logic inside a SQL query.
-- ============================================================
-- 8a. Classify each row in 'College' based on NULL check or match in 'Results'
SELECT 
    c.id,
    c.name,
    CASE
        WHEN c.name IS NULL THEN 'Missing Name'
        WHEN EXISTS (
            SELECT 1 FROM Results r
            WHERE r.id = c.id AND r.name = c.name
        ) THEN 'Passed (Found in Results)'
        ELSE 'Not Found in Results'
    END AS status
FROM College c;

-- 8b. Adjust scores in 'Marks' by student name (using the exact note dataset)
SELECT
    score,
    CASE name
        WHEN 'tim'  THEN score * 2
        WHEN 'sam'  THEN score - 25
        WHEN 'tina' THEN score * 3
        ELSE score
    END AS NewScore,
    name
FROM Marks;