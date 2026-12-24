-- ============================================================================
-- 1. CREATE NEW SCHEMA & TABLES (Safe Reset)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS subqueries_demo;
USE subqueries_demo;

DROP TABLE IF EXISTS citizenloc;
DROP TABLE IF EXISTS citizens;

-- Table 1: citizenloc (stores each citizen's location)
CREATE TABLE citizenloc (
    Name     VARCHAR(50) NOT NULL,
    Location VARCHAR(50) NOT NULL
);

-- Table 2: citizens (stores each citizen's age and years of experience)
CREATE TABLE citizens (
    Name VARCHAR(50) NOT NULL,
    age  INT NOT NULL,
    exp  INT NOT NULL
);

-- Seed exact rows from the screenshot
INSERT INTO citizenloc (Name, Location) VALUES
    ('rahul',  'california'),
    ('george', 'california'),
    ('flex',   'texas'),
    ('steve',  'california'),
    ('husain', 'chicago');

INSERT INTO citizens (Name, age, exp) VALUES
    ('rahul',  34,  6),
    ('subash', 34,  6),  -- Note: exists in 'citizens' only (no row in 'citizenloc')
    ('george', 41, 10),
    ('flex',   23, 15),
    ('husain', 10,  0),
    ('steve',  24,  7);

-- Quick sanity check
SELECT * FROM citizenloc;
SELECT * FROM citizens;


-- ============================================================================
-- 2. SUBQUERY QUESTIONS FROM THE SCREENSHOT
-- ============================================================================

-- Q1: "What is the age of the people located in california?"
-- Multi-row subquery: the inner query returns MULTIPLE names
-- ('rahul', 'george', 'steve'), so the outer query MUST use IN (not =).
SELECT Name, age
FROM citizens
WHERE Name IN (
    SELECT Name
    FROM citizenloc
    WHERE LOWER(Location) = 'california'
);


-- Single-row (scalar) subquery for Texas:
-- Inner query returns only 1 row ('flex'), so '=' is valid here.
SELECT name, age
FROM citizens
WHERE name = (
    SELECT name
    FROM citizenloc
    WHERE location = 'texas'
);

-- Q2: "Experience of the people located in Chicago"
-- Single-row subquery (in this dataset, only 'husain' is in chicago).
-- Using IN is still safer than '=' because it won't fail with
-- "Error 1242: Subquery returns more than 1 row" if more Chicago rows are added later.
SELECT Name, exp
FROM citizens
WHERE Name IN (
    SELECT Name
    FROM citizenloc
    WHERE LOWER(Location) = 'chicago'
);

-- Alternative with '=' (ONLY works when inner query is guaranteed to return 1 row):
SELECT Name, exp
FROM citizens
WHERE Name = (
    SELECT Name
    FROM citizenloc
    WHERE LOWER(Location) = 'chicago'
);


-- ============================================================================
-- 3. BONUS SUBQUERY PATTERNS (Common in QA & SQL Interviews)
-- ============================================================================

-- A. Scalar subquery with aggregate: citizens older than the average age
SELECT Name, age
FROM citizens
WHERE age > (SELECT AVG(age) FROM citizens);

-- B. NOT IN subquery: citizens with NO location record (finds 'subash')
SELECT Name, age, exp
FROM citizens
WHERE Name NOT IN (
    SELECT Name
    FROM citizenloc
    WHERE Name IS NOT NULL  -- Always guard NOT IN against NULLs
);

-- C. EXISTS subquery (often faster and NULL-safe compared to IN / NOT IN)
SELECT c.Name, c.age
FROM citizens c
WHERE EXISTS (
    SELECT 1
    FROM citizenloc l
    WHERE l.Name = c.Name
      AND LOWER(l.Location) = 'california'
);

-- D. Equivalent INNER JOIN (good to know for interview comparisons)
SELECT c.Name, c.age
FROM citizens c
INNER JOIN citizenloc l ON c.Name = l.Name
WHERE LOWER(l.Location) = 'california';

-- ============================================================================
-- SQL JOINS: USAGE, ADVANTAGES & QA EXAMPLES (subqueries_demo)
-- ============================================================================
-- What JOINs do:
--   Combine rows from two or more tables using a related column (ideally an
--   indexed primary/foreign key pair, or a shared key like Name in demos).
--   Unlike WHERE subqueries (which only filter), JOINs let you project
--   columns from every participating table in one result set.
--
-- Core JOIN types:
--   - INNER JOIN : Only matching rows in both tables (e.g., active records
--                  present in both citizens and citizenloc).
--   - LEFT JOIN  : All rows from left table + matches from right (NULL if
--                  missing). Great for orphan/missing-link QA checks.
--   - RIGHT JOIN : All rows from right table + matches from left (usually
--                  rewritten as LEFT JOIN for readability).
--   - CROSS JOIN : Cartesian product (every row x every row). Useful for
--                  combinatorial test matrices (roles x environments).
--   - SELF JOIN  : Table joined to itself using aliases. Useful for
--                  hierarchies or duplicate-detection checks.
--
-- Advantages (especially vs. subqueries):
--   1. Cross-table output: Return columns from both tables (e.g., Location
--      alongside age and exp) without extra scalar subqueries.
--   2. Cleaner multi-table filters: Keep conditions flat and readable instead
--      of nesting multiple IN blocks.
--   3. Optimizer flexibility: Enables hash, merge, or nested-loop plans when
--      join keys are indexed.
--   4. Explicit relationships: ON clauses document how tables connect.
--   5. Direct gap/coverage checks: LEFT JOIN ... WHERE right.id IS NULL.
--
-- QA & interview watch-outs:
--   - Fan-out (row multiplication): Duplicate join keys multiply rows; verify
--     counts and DISTINCT expectations.
--   - Join keys & casing: Prefer indexed IDs over text names in production.
--   - Standardize on LEFT JOIN over RIGHT JOIN so the primary table stays first.
-- ============================================================================

USE subqueries_demo;

-- Multi-table projection (returns columns from both citizens and citizenloc)
SELECT c.Name, l.Location, c.age, c.exp
FROM citizens c
INNER JOIN citizenloc l
    ON c.Name = l.Name
WHERE l.Location = 'california';

-- QA orphan/missing-data check (finds 'subash' with no matching location)
SELECT c.Name, c.age, l.Location
FROM citizens c
LEFT JOIN citizenloc l
    ON c.Name = l.Name
WHERE l.Location IS NULL;

-- ============================================================================
-- INNER JOIN EXAMPLE: CROSS-TABLE PROJECTION & FILTERING
-- ============================================================================
-- USE demo;
--   Switches the active database context to 'demo'. Note: if 'citizens' and
--   'citizenloc' were created in 'subqueries_demo', run this against that
--   schema instead (or create the tables in 'demo' first).
--
-- SELECT c.name, cl.location, c.age
--   Projects columns from both tables; qualifying 'name' with 'c.' avoids
--   ambiguous-column errors since both tables have a 'name' column.
--
-- FROM citizens AS c
--   Starts from 'citizens' and aliases it as 'c' ('AS' is optional in MySQL).
--
-- JOIN citizenloc AS cl
--   Defaults to an INNER JOIN, returning only rows with matches in both tables.
--
-- ON c.name = cl.name
--   Joins rows where the citizen's name matches the location record's name.
--
-- WHERE cl.location = 'california'
--   Filters the joined rows to California (screenshot was cut off mid-string).
--   Expected matches (with sample data): rahul (34), george (41), steve (24);
--   excludes 'subash' (no location row) and 'flex' (texas).
--
-- QA watch-outs:
--   - Schema check: verify whether the tables live in 'demo' or 'subqueries_demo'.
--   - Fan-out risk: joining on non-unique 'name' instead of an ID can duplicate
--     rows if duplicate names exist in either table.
-- ============================================================================

USE subqueries_demo;

SELECT c.name, cl.location, c.age
FROM citizens AS c
JOIN citizenloc AS cl
    ON c.name = cl.name
WHERE cl.location = 'california';