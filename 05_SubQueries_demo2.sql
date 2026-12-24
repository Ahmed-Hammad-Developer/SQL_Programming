-- ============================================================================
-- COMPANY & ESTABLISHED TABLES (Clean Reset)
-- ============================================================================
USE subqueries_demo;

DROP TABLE IF EXISTS company;
DROP TABLE IF EXISTS Established;

-- Branch-level employee counts per company
CREATE TABLE company (
    Name      VARCHAR(50) NOT NULL,
    Branch    VARCHAR(50) NOT NULL,
    employees INT NOT NULL
);

-- Establishment year per company (note mixed casing: 'google' vs 'Google')
CREATE TABLE Established (
    Name VARCHAR(50) NOT NULL,
    year INT NOT NULL
);

INSERT INTO company (Name, Branch, employees) VALUES
    ('QAClickAcademy', 'US',      20),
    ('Google',         'US',     500),
    ('Yahoo',          'Canada', 250),
    ('Google',         'India',  400),
    ('QAClickAcademy', 'India',   75),
    ('QAClickAcademy', 'UK',      10),
    ('QAClickAcademy', 'Canada',  30),
    ('Yahoo',          'US',     200),
    ('Yahoo',          'India',  150),
    ('Facebook',       'US',      50);

INSERT INTO Established (Name, year) VALUES
    ('qaclickacademy', 2010),
    ('google',         1990),
    ('yahoo',          1992),
    ('facebook',       1992);


-- ============================================================================
-- QUERY: Total Employees count of company/companies established in 1990
-- ============================================================================

-- Option 1: INNER JOIN + GROUP BY (recommended when projecting year/company)
-- LOWER(c.Name) = LOWER(e.Name) handles casing differences ('Google' vs 'google').
SELECT
    c.Name,
    e.year,
    SUM(c.employees) AS total_employees
FROM company AS c
INNER JOIN Established AS e
    ON LOWER(c.Name) = LOWER(e.Name)
WHERE e.year = 1990
GROUP BY c.Name, e.year;

-- Option 2: Subquery with IN (filter-only approach)
SELECT
    SUM(employees) AS total_employees
FROM company
WHERE LOWER(Name) IN (
    SELECT LOWER(Name)
    FROM Established
    WHERE year = 1990
);

USE subqueries_demo;

-- ============================================================================
-- MIN EMPLOYEES IN A BRANCH FOR COMPANIES ESTABLISHED AFTER 1990
-- ============================================================================

-- Option 1: Per-company minimum branch headcount (JOIN + GROUP BY)
-- Filters to year > 1990 (excludes Google = 1990), joins on case-normalized
-- company names, and finds the smallest branch count for each company.
SELECT
    c.Name,
    e.year,
    MIN(c.employees) AS min_branch_employees
FROM company AS c
INNER JOIN Established AS e
    ON LOWER(c.Name) = LOWER(e.Name)
WHERE e.year > 1990
GROUP BY c.Name, e.year;

-- Option 2: Single overall minimum across all qualifying companies (JOIN)
SELECT
    MIN(c.employees) AS overall_min_branch_employees
FROM company AS c
INNER JOIN Established AS e
    ON LOWER(c.Name) = LOWER(e.Name)
WHERE e.year > 1990;

-- Option 3: Subquery filter equivalent (when you only need company rows)
SELECT
    MIN(employees) AS overall_min_branch_employees
FROM company
WHERE LOWER(Name) IN (
    SELECT LOWER(Name)
    FROM Established
    WHERE year > 1990
);