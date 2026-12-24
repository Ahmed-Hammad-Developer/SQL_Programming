-- ============================================================
-- SQL CONSTRAINTS: Detailed Examples & Documentation
-- Database: demo | File: sql_constraints_demo.sql
-- Covers: NOT NULL, DEFAULT, UNIQUE, CHECK, PRIMARY KEY
-- ============================================================

CREATE DATABASE IF NOT EXISTS demo;
USE demo;

-- ============================================================
-- 1. NOT NULL Constraint
-- Purpose:
--   By default, a column can hold NULL values. Adding NOT NULL
--   enforces that a column MUST have a non-NULL value on every
--   INSERT or UPDATE.
--
-- Notes from images:
--   - `constab` has `flightid INTEGER NOT NULL` -> rejects NULL.
--   - `constab1` has `flightid INTEGER` (nullable) -> allows NULL.
--   - `DESCRIBE constab;` shows the `Null` column as `NO` for
--     `flightid` and `YES` for `flightname`.
-- ============================================================
DROP TABLE IF EXISTS constab;
CREATE TABLE constab (
    flightname VARCHAR(20),
    flightid INTEGER NOT NULL
);

DROP TABLE IF EXISTS constab1;
CREATE TABLE constab1 (
    flightname VARCHAR(20),
    flightid INTEGER
);

-- Inspect structure (Null column: flightname = YES, flightid = NO)
DESCRIBE constab;

-- Valid insert into constab1 (allows NULL in flightid)
INSERT INTO constab1 VALUES ('abcd', NULL);

-- Valid insert into constab (non-NULL flightid)
INSERT INTO constab VALUES ('abcd', 101);

-- INVALID insert (commented out so the script runs cleanly):
-- Error: Column 'flightid' cannot be null
-- INSERT INTO constab VALUES ('abcd', NULL);

SELECT * FROM constab;
SELECT * FROM constab1;

-- ============================================================
-- 2. DEFAULT Constraint
-- Purpose:
--   Provides a fallback value when an INSERT statement omits
--   that column. Note: explicitly inserting NULL still sets
--   NULL (unless the column is also NOT NULL).
--
-- Notes from images:
--   - `constab2` has `age INT DEFAULT 25`.
--   - Inserting only `(name)` sets `age` automatically to 25.
-- ============================================================
DROP TABLE IF EXISTS constab2;
CREATE TABLE constab2 (
    name VARCHAR(20),
    age INT DEFAULT 25
);

-- Omitting `age` uses DEFAULT 25
INSERT INTO constab2 (name) VALUES ('jack');

-- Explicitly providing `age` overrides the default
INSERT INTO constab2 (name, age) VALUES ('alice', 30);

SELECT * FROM constab2;

-- ============================================================
-- 3. UNIQUE Constraint
-- Purpose:
--   Ensures all values in a column (or column combination)
--   are distinct. Prevents duplicate entries.
--   (Note: In MySQL, multiple NULLs are generally allowed in
--   a UNIQUE column unless NOT NULL is also specified.)
--
-- Notes from images:
--   - `constab3` has `id INTEGER UNIQUE` -> inserting ('jack', 21)
--     succeeds, then ('jill', 21) fails with duplicate entry.
--   - `constab4` has NO UNIQUE constraint -> allows both rows.
-- ============================================================
DROP TABLE IF EXISTS constab3;
CREATE TABLE constab3 (
    name VARCHAR(20),
    id INTEGER UNIQUE
);

DROP TABLE IF EXISTS constab4;
CREATE TABLE constab4 (
    name VARCHAR(20),
    id INTEGER
);

-- Valid insert into constab3
INSERT INTO constab3 (name, id) VALUES ('jack', 21);

-- INVALID insert into constab3 (commented out):
-- Error: Duplicate entry '21' for key 'constab3.id'
-- INSERT INTO constab3 (name, id) VALUES ('jill', 21);

-- Both inserts succeed in constab4 (no UNIQUE constraint)
INSERT INTO constab4 (name, id) VALUES ('jack', 21);
INSERT INTO constab4 (name, id) VALUES ('jill', 21);

SELECT * FROM constab3;
SELECT * FROM constab4;

-- ============================================================
-- 4. CHECK Constraint
-- Purpose:
--   Ensures values in a column (or across columns) satisfy a
--   boolean condition before INSERT or UPDATE succeeds.
--   Improves data quality at the database level.
--   (Note: Enforced in MySQL 8.0.16+; earlier versions parsed
--   it without enforcing it.)
-- ============================================================
DROP TABLE IF EXISTS employees_check;
CREATE TABLE employees_check (
    emp_id INT,
    name VARCHAR(50),
    age INT,
    salary DECIMAL(10, 2),
    CONSTRAINT chk_age CHECK (age >= 18),
    CONSTRAINT chk_salary CHECK (salary > 0)
);

-- Valid insert
INSERT INTO employees_check VALUES (1, 'Omar', 28, 45000.00);

-- INVALID inserts (commented out):
-- Fails chk_age:
-- INSERT INTO employees_check VALUES (2, 'Ali', 16, 30000.00);
-- Fails chk_salary:
-- INSERT INTO employees_check VALUES (3, 'Mona', 25, -500.00);

SELECT * FROM employees_check;

-- ============================================================
-- 5. PRIMARY KEY Constraint
-- Purpose:
--   Uniquely identifies each row in a table.
--   Automatically combines NOT NULL + UNIQUE, and a table can
--   have only ONE PRIMARY KEY (which may be composite, i.e.,
--   spanning multiple columns).
--
-- Notes from images:
--   - `empdb` defines `PRIMARY KEY(empid)` at table level.
--   - `empid` cannot be NULL and cannot be duplicated.
-- ============================================================
DROP TABLE IF EXISTS empdb;
CREATE TABLE empdb (
    empid INT,
    name VARCHAR(20),
    branch VARCHAR(20),
    PRIMARY KEY (empid)
);

-- Valid inserts
INSERT INTO empdb VALUES (1, 'Sara', 'Cairo');
INSERT INTO empdb VALUES (2, 'Karim', 'Alexandria');

-- INVALID inserts (commented out):
-- Duplicate primary key:
-- INSERT INTO empdb VALUES (1, 'Nadia', 'Giza');
-- NULL primary key:
-- INSERT INTO empdb VALUES (NULL, 'Tarek', 'Cairo');

SELECT * FROM empdb;

-- Bonus: Composite PRIMARY KEY example (uniqueness across pair)
DROP TABLE IF EXISTS course_enrollments;
CREATE TABLE course_enrollments (
    student_id INT,
    course_id INT,
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO course_enrollments VALUES (10, 101);
INSERT INTO course_enrollments VALUES (10, 102); -- Allowed (different course)
-- INSERT INTO course_enrollments VALUES (10, 101); -- Blocked (duplicate pair)

SELECT * FROM course_enrollments;