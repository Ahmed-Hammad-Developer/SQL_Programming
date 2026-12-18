-- ============================================================================
-- 1. CREATE A LOCAL 'world' DATABASE (DDL - Data Definition Language)
-- ============================================================================

-- Creates 'world' only if it doesn't exist so re-running the script is safe.
CREATE DATABASE IF NOT EXISTS world;

-- Switches active database context to 'world'.
USE world;

-- Removes 'city' if present so the script always starts from a clean state.
DROP TABLE IF EXISTS city;

-- Defines the 'city' table with primary key and NOT NULL constraints.
CREATE TABLE city (
    ID          INT AUTO_INCREMENT PRIMARY KEY,
    Name        VARCHAR(50) NOT NULL,
    CountryCode CHAR(3) NOT NULL,
    District    VARCHAR(50) NOT NULL,
    Population  INT NOT NULL
);

-- Seeds sample city records.
INSERT INTO city (Name, CountryCode, District, Population) VALUES
    ('Cairo',     'EGY', 'Cairo',          9540000),
    ('Giza',      'EGY', 'Giza',           8800000),
    ('New York',  'USA', 'New York',       8336000),
    ('Charlotte', 'USA', 'North Carolina',  885000),
    ('Miami',     'USA', 'Florida',         442000);

-- Verifies all rows in 'city'.
SELECT * FROM city;


-- ============================================================================
-- 2. RECREATE 'qadbt' & 'employeeinfo' (Clean Reset for QA Practice)
-- ============================================================================

-- Creates 'qadbt' only if it doesn't exist.
CREATE DATABASE IF NOT EXISTS qadbt;

-- Switches active database context to 'qadbt'.
USE qadbt;

-- Drops 'employeeinfo' at the top before recreating it.
DROP TABLE IF EXISTS employeeinfo;

-- Creates 'employeeinfo' (gender allows NULL so IS NULL / IS NOT NULL can be tested).
CREATE TABLE employeeinfo (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    name     VARCHAR(20) NOT NULL,
    location VARCHAR(20) NOT NULL,
    age      INT NOT NULL,
    gender   VARCHAR(10) NULL
);

-- Seeds test data covering duplicates, age ranges, locations, and NULL gender.
INSERT INTO employeeinfo (name, location, age, gender) VALUES
    ('sam',   'newyork',   21, 'female'),
    ('sam',   'newyork',   28, 'female'),
    ('ham',   'cairo',     21, 'male'),
    ('tam',   'giza',      25, NULL),
    ('ram',   'newyork',   30, 'male'),
    ('nora',  'florida',   20, 'female'),
    ('liam',  'florida',   26, NULL),
    ('maya',  'charlotte', 24, 'female');


-- ============================================================================
-- 3. CORE PROJECTION & DISTINCT QUERIES
-- ============================================================================

-- Projects only age and gender columns.
SELECT age, gender FROM employeeinfo;

-- Returns all columns and rows.
SELECT * FROM employeeinfo;

-- Returns unique employee names (removes duplicate 'sam').
SELECT DISTINCT name FROM employeeinfo;


-- ============================================================================
-- 4. COMPARISON OPERATORS (=, != / <>, <, <=, >, >=)
-- ============================================================================

-- Equal to (=)
SELECT name, location FROM employeeinfo WHERE location = 'newyork';

-- Not equal to (!= and <> are equivalent in standard SQL/MySQL)
SELECT name, location FROM employeeinfo WHERE location <> 'cairo';
SELECT name, location FROM employeeinfo WHERE location != 'cairo';

-- Less than (<) and less than or equal to (<=)
SELECT name, age FROM employeeinfo WHERE age < 25;
SELECT name, age FROM employeeinfo WHERE age <= 25;

-- Greater than (>) and greater than or equal to (>=)
SELECT name, age FROM employeeinfo WHERE age > 25;
SELECT name, age FROM employeeinfo WHERE age >= 25;


-- ============================================================================
-- 5. LOGICAL OPERATORS (AND, OR, NOT) & PRECEDENCE
-- ============================================================================

-- AND: both conditions must be true.
SELECT name, age FROM employeeinfo WHERE location = 'newyork' AND age > 23;

-- OR with parentheses: evaluates (florida AND age < 23) first, then charlotte.
SELECT name, location, age
FROM employeeinfo
WHERE (location = 'florida' AND age < 23) OR location = 'charlotte';

-- NOT: negates a condition.
SELECT name, location FROM employeeinfo WHERE NOT location = 'newyork';


-- ============================================================================
-- 6. MEMBERSHIP OPERATORS (IN, NOT IN)
-- ============================================================================

-- IN: matches any value in the list (shorthand for multiple ORs).
SELECT name, location
FROM employeeinfo
WHERE location IN ('newyork', 'florida', 'charlotte');

-- NOT IN: excludes values in the list.
-- Note: if the list contains a NULL, NOT IN can return no rows in SQL.
SELECT name, location
FROM employeeinfo
WHERE location NOT IN ('cairo', 'giza');


-- ============================================================================
-- 7. RANGE OPERATORS (BETWEEN, NOT BETWEEN)
-- ============================================================================

-- BETWEEN: inclusive on both ends (equivalent to age >= 21 AND age <= 28).
SELECT name, age
FROM employeeinfo
WHERE age BETWEEN 21 AND 28;

-- NOT BETWEEN: outside the inclusive range.
SELECT name, age
FROM employeeinfo
WHERE age NOT BETWEEN 21 AND 28;


-- ============================================================================
-- 8. PATTERN MATCHING OPERATORS (LIKE, NOT LIKE)
-- ============================================================================

-- LIKE with wildcards: '%' = 0 or more chars, '_' = exactly 1 char.
SELECT name FROM employeeinfo WHERE name LIKE '%am';      -- ends with 'am'
SELECT name FROM employeeinfo WHERE name LIKE 'n%';       -- starts with 'n'
SELECT name FROM employeeinfo WHERE name LIKE '_am';      -- 3 chars ending in 'am'
SELECT name FROM employeeinfo WHERE name LIKE '__m';      -- 3 chars ending in 'm'
-- NOT LIKE: excludes matching patterns.
SELECT name, location FROM employeeinfo WHERE location NOT LIKE '%york%';


-- ============================================================================
-- 9. NULL CHECK OPERATORS (IS NULL, IS NOT NULL)
-- ============================================================================

-- IS NULL: never use '= NULL' because NULL is unknown, not a value.
SELECT id, name, gender FROM employeeinfo WHERE gender IS NULL;

-- IS NOT NULL: returns rows where gender has a value.
SELECT id, name, gender FROM employeeinfo WHERE gender IS NOT NULL;


-- ============================================================================
-- 10. ARITHMETIC OPERATORS (+, -, *, /, %)
-- ============================================================================

-- Computes derived values in SELECT without mutating stored data.
SELECT
    name,
    age,
    age + 5       AS age_in_5_years,
    age - 1       AS age_last_year,
    age * 2       AS age_doubled,
    age / 2.0     AS age_halved,
    age % 2       AS age_mod_2          -- 0 = even, 1 = odd
FROM employeeinfo;

-- Make sure you're pointing to the right database
USE qadbt;

-- ============================================================================
-- 1. BASIC SORTING (ASC vs DESC)
-- ============================================================================

-- Sort by name alphabetically (A to Z). ASC is the default, so it's optional.
SELECT * FROM employeeinfo
ORDER BY name ASC;

-- Sort by age from oldest to youngest (descending).
SELECT name, age FROM employeeinfo
ORDER BY age DESC;


-- ============================================================================
-- 2. MULTI-COLUMN SORTING (Tie-breakers)
-- ============================================================================

-- First sorts by location (A to Z); if two employees share the same location
-- (like 'sam', 'sam', and 'ram' in 'newyork'), it breaks the tie by age (oldest first).
SELECT name, location, age FROM employeeinfo
ORDER BY location ASC, age DESC;


-- ============================================================================
-- 3. COMBINING WHERE + ORDER BY
-- ============================================================================

-- Always filter rows FIRST with WHERE, then sort the remaining results with ORDER BY.
SELECT name, location, age FROM employeeinfo
WHERE location IN ('newyork', 'florida', 'charlotte')
ORDER BY age ASC;


-- ============================================================================
-- 4. SORTING BY A COMPUTED COLUMN (ALIAS) OR POSITION
-- ============================================================================

-- Sort by an alias defined in the SELECT list
SELECT name, age, age + 5 AS age_in_5_years
FROM employeeinfo
ORDER BY age_in_5_years DESC;

-- Sort by column position (2 = second column in SELECT, which is 'age')
-- Note: works, but using the actual column name is safer and clearer.
SELECT name, age FROM employeeinfo
ORDER BY 2 DESC;


-- ============================================================================
-- 5. SORTING + LIMIT (Top-N Queries — very common in interviews!)
-- ============================================================================

-- Get the single oldest employee
SELECT name, age FROM employeeinfo
ORDER BY age DESC
LIMIT 1;

-- Get the 2nd oldest employee (skip the 1st row, return the next 1 row)
SELECT name, age FROM employeeinfo
ORDER BY age DESC
LIMIT 1 OFFSET 1;
-- (In MySQL, shorthand is: LIMIT 1, 1)


-- ============================================================================
-- 6. HANDLING NULL VALUES IN SORTING (MySQL behavior)
-- ============================================================================

-- In MySQL, NULL values are treated as the LOWEST values:
--   ASC  -> NULLs appear FIRST
--   DESC -> NULLs appear LAST
SELECT name, gender FROM employeeinfo
ORDER BY gender ASC;

-- Force NULLs to the BOTTOM even when sorting ASC (using IS NULL boolean sort: 0 before 1)
SELECT name, gender FROM employeeinfo
ORDER BY (gender IS NULL) ASC, gender ASC;