-- ============================================================================
-- LEFT JOIN vs RIGHT JOIN (with INNER JOIN Baseline)
-- ============================================================================
-- Rule of thumb:
--   - INNER JOIN : Only rows where join keys match in BOTH tables.
--   - LEFT JOIN  : ALL rows from the LEFT table + matches from RIGHT
--                  (NULLs for non-matching RIGHT columns).
--   - RIGHT JOIN : ALL rows from the RIGHT table + matches from LEFT
--                  (NULLs for non-matching LEFT columns).
--
-- Interview / QA note:
--   - Prefer LEFT JOIN over RIGHT JOIN in real codebases so the primary
--     business entity stays first and queries are easier to scan.
--   - Anti-join pattern: LEFT JOIN ... WHERE right.id IS NULL finds rows in
--     the left table that have NO matching record on the right.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS joins_demo;
USE joins_demo;

DROP TABLE IF EXISTS Grades;
DROP TABLE IF EXISTS StudentDetails_RO;

-- Backticks are used because the sheet names 'StudentDetails RO' with a space.
CREATE TABLE StudentDetails_RO (
    Name     VARCHAR(50) NOT NULL,
    id       INT PRIMARY KEY,
    Age      INT NOT NULL,
    Gender   VARCHAR(20) NOT NULL,
    Location VARCHAR(50) NOT NULL
);

CREATE TABLE Grades (
    Grade VARCHAR(5) NOT NULL,
    Id    INT PRIMARY KEY
);

INSERT INTO StudentDetails_RO (Name, id, Age, Gender, Location) VALUES
    ('sai',     1, 12, 'female', 'spain'),
    ('Baba',    2, 15, 'Male',   'Newyork'),
    ('ram',     3, 15, 'Male',   'spain'),
    ('raghu',   4, 15, 'female', 'Newyork'),
    ('ajay',    5, 12, 'Male',   'Nijeria'),
    ('matrhru', 6, 12, 'male',   'spain');

INSERT INTO Grades (Grade, Id) VALUES
    ('A', 2),
    ('B', 3),
    ('A', 4),
    ('C', 5),
    ('B', 7);


-- ----------------------------------------------------------------------------
-- 1. INNER JOIN — "Get the Student Details of RO with Results who passed in exams"
-- ----------------------------------------------------------------------------
-- Only students whose id appears in Grades (ids: 2, 3, 4, 5).
SELECT
    s.Name,
    s.id,
    s.Gender,
    s.Age,
    g.Gradecitizenloc
FROM StudentDetails_RO AS s
INNER JOIN Grades AS g
    ON s.id = g.Id;


-- ----------------------------------------------------------------------------
-- 2. LEFT JOIN — "Get the Student Details of RO with result who appeared in exams"
-- ----------------------------------------------------------------------------
-- Keeps ALL 6 students from StudentDetails_RO.
-- 'sai' (1) and 'matrhru' (6) have no row in Grades, so Grade is NULL.
SELECT
    s.Name,
    s.id,
    s.Gender,
    s.Age,
    g.Grade
FROM StudentDetails_RO AS s
LEFT JOIN Grades AS g
    ON s.id = g.Id;


-- ----------------------------------------------------------------------------
-- 3. RIGHT JOIN — "Get the All Student Details with Result who Passed in exa..."
-- ----------------------------------------------------------------------------
-- Keeps ALL 5 rows from Grades.
-- Grade 'B' for Id = 7 has no matching student, so student columns are NULL.
SELECT
    s.Name,
    s.id,
    s.Gender,
    s.Age,
    g.Grade
FROM StudentDetails_RO AS s
RIGHT JOIN Grades AS g
    ON s.id = g.Id;


-- ----------------------------------------------------------------------------
-- 4. BONUS QA CHECKS (Orphan / Data-Integrity Queries)
-- ----------------------------------------------------------------------------

-- Students with NO grade record (anti-join using LEFT JOIN)
SELECT s.Name, s.id, s.Location
FROM StudentDetails_RO AS s
LEFT JOIN Grades AS g
    ON s.id = g.Id
WHERE g.Id IS NULL;

-- Grades with NO matching student record (orphaned grade row: Id = 7)
SELECT g.Id, g.Grade
FROM StudentDetails_RO AS s
RIGHT JOIN Grades AS g
    ON s.id = g.Id
WHERE s.id IS NULL;

USE joins_demo;

-- ============================================================================
-- 1. BOTTOM-ROW PROMPT QUERIES (From the Screenshot)
-- ============================================================================
-- Note: 'Grades' has no explicit 'Passed' flag column, so these assume
-- recorded grades represent exam results (optionally filter Grade IN ('A','B')).

-- A. "Get the Student Details of RO with Results who passed in exams"
--    INNER JOIN returns only students who have a matching row in Grades.
SELECT
    s.Name,
    s.id,
    s.Gender,
    s.Age,
    s.Location,
    g.Grade
FROM StudentDetails_RO AS s
INNER JOIN Grades AS g
    ON s.id = g.Id;

-- B. "Get the Student Details of RO with result who appeared in exams"
--    LEFT JOIN keeps all RO students; those without a Grades row show NULL.
SELECT
    s.Name,
    s.id,
    s.Gender,
    s.Age,
    s.Location,
    g.Grade
FROM StudentDetails_RO AS s
LEFT JOIN Grades AS g
    ON s.id = g.Id;

-- C. "Get the All Student Details with Result who Passed in exa..."
--    RIGHT JOIN keeps all Grades rows (including orphaned Id = 7 -> NULLs).
SELECT
    s.Name,
    s.id,
    s.Gender,
    s.Age,
    s.Location,
    g.Id AS Grade_Student_Id,
    g.Grade
FROM StudentDetails_RO AS s
RIGHT JOIN Grades AS g
    ON s.id = g.Id;


-- ============================================================================
-- 2. FULL OUTER JOIN (MySQL Emulation via UNION)
-- ============================================================================
-- MySQL does not have a native FULL OUTER JOIN keyword, so combine
-- LEFT JOIN and RIGHT JOIN (using UNION, not UNION ALL, to deduplicate matches).
SELECT
    s.Name,
    s.id,
    s.Gender,
    s.Age,
    g.Id AS Grade_Id,
    g.Grade
FROM StudentDetails_RO AS s
LEFT JOIN Grades AS g
    ON s.id = g.Id

UNION

SELECT
    s.Name,
    s.id,
    s.Gender,
    s.Age,
    g.Id AS Grade_Id,
    g.Grade
FROM StudentDetails_RO AS s
RIGHT JOIN Grades AS g
    ON s.id = g.Id;


-- ============================================================================
-- 3. CROSS JOIN (Cartesian Product — Useful for Test Matrices)
-- ============================================================================
-- Pairs every student with every grade row (6 x 5 = 30 rows).
SELECT
    s.Name,
    g.Grade
FROM StudentDetails_RO AS s
CROSS JOIN Grades AS g;


-- ============================================================================
-- 4. SELF JOIN (Comparing Rows Within the Same Table)
-- ============================================================================
-- Example: find pairs of students who share the same Age and Location.
SELECT
    s1.Name AS student_1,
    s2.Name AS student_2,
    s1.Age,
    s1.Location
FROM StudentDetails_RO AS s1
INNER JOIN StudentDetails_RO AS s2
    ON s1.Age = s2.Age
   AND s1.Location = s2.Location
   AND s1.id < s2.id;  -- Prevents self-pairs and duplicate (A,B)/(B,A) pairs
   
-- Quick Interview Takeaways
-- MySQL FULL OUTER JOIN: Always mention LEFT JOIN UNION RIGHT JOIN—and note that UNION ALL would duplicate the overlapping INNER JOIN rows.
-- SELF JOIN deduplication: Using s1.id < s2.id is a clean habit when pairing rows so you don't get (ram, ram) or both (ram, baba) and (baba, ram).