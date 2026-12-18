DROP TABLE IF EXISTS EmployeInfo;
-- ============================================================================
-- 1. DATABASE CREATION & SELECTION (DDL - Data Definition Language)
-- ============================================================================

-- Creates a new database named 'Qadbt'.
CREATE DATABASE Qadbt;

-- Selects 'Qadbt' as the active database so all following queries run inside it.
USE Qadbt;


-- ============================================================================
-- 2. TABLE CREATION & INSPECTION (DDL)
-- ============================================================================

-- Creates a table with 4 columns and defines their data types:
--   name, location -> VARCHAR(20): variable-length string, max 20 characters.
--   id, age        -> INT: whole integer numbers.
CREATE TABLE EmployeInfo (
    name VARCHAR(20),
    id INT,
    location VARCHAR(20),
    age INT
);

-- Displays the table structure (column names, data types, NULL rules, keys).
-- Note: In SQL Server you would use sp_help 'EmployeInfo' instead of DESCRIBE.
DESCRIBE EmployeInfo;


-- ============================================================================
-- 3. INSERTING DATA (DML - Data Manipulation Language)
-- ============================================================================

-- Inserts 4 rows into the table. Because column names aren't listed, values
-- MUST match the exact order the columns were created in.
INSERT INTO EmployeInfo VALUES ('sam', 1, 'newwork', 21);
INSERT INTO EmployeInfo VALUES ('ham', 2, 'cairo', 21);
INSERT INTO EmployeInfo VALUES ('tam', 3, 'giza', 21);
INSERT INTO EmployeInfo VALUES ('ram', 4, 'fayom', 21);


-- ============================================================================
-- 4. RETRIEVING / READING DATA (DQL - Data Query Language)
-- ============================================================================

-- The asterisk (*) selects ALL columns and ALL rows from the table.
SELECT * FROM EmployeInfo;

-- Explicitly lists all columns (better practice than SELECT * in production).
SELECT name, id, location, age FROM EmployeInfo;

-- Selects only specific columns (projection).
SELECT name, age FROM EmployeInfo;


-- ============================================================================
-- 5. MODIFYING TABLE STRUCTURE (DDL - ALTER)
-- ============================================================================

-- ⚠️ NOTE: Below, the table name changes from 'EmployeInfo' (one 'e') to
-- 'Employeeinfo' (two 'e's). In MySQL/SQL, this will throw a "Table doesn't
-- exist" error unless the names match exactly.

-- Adds a new column named 'gender' to the table (existing rows get NULL).
ALTER TABLE Employeeinfo ADD gender VARCHAR(20);

-- (Commented out) Modifies an existing column's data type or size.
-- In SQL Server, use: ALTER COLUMN instead of MODIFY.
-- ALTER TABLE Employeeinfo MODIFY gender VARCHAR(20);

-- Permanently removes the 'gender' column and all data inside it.
ALTER TABLE Employeeinfo DROP gender;

-- Re-checks the table structure to confirm 'gender' was removed.
DESCRIBE Employeeinfo;

-- Adds 'gender' back, this time restricting its max length to 10 characters.
ALTER TABLE Employeeinfo ADD gender VARCHAR(10);

-- Displays all rows so you can verify the new column shows NULL values.
SELECT * FROM Employeeinfo;


-- ============================================================================
-- 6. UPDATING & DELETING ROWS (DML)
-- ============================================================================

-- Updates the 'gender' column for specific rows matching the WHERE condition.
-- ⚠️ WARNING: Always include a WHERE clause, or ALL rows will be updated!
UPDATE Employeeinfo SET gender = 'female' WHERE name = 'sam';
UPDATE Employeeinfo SET gender = 'male'   WHERE name = 'ram';
UPDATE Employeeinfo SET gender = 'male'   WHERE name = 'tam';

-- ⚠️ Bug catch: 'nam' does not exist in the table ('ham' was inserted earlier),
-- so this query runs without error but updates 0 rows.
UPDATE Employeeinfo SET gender = 'male'   WHERE name = 'nam';

-- Deletes row(s) where name equals 'lam'.
-- ⚠️ Bug catch: 'lam' was never inserted, so 0 rows are affected.
-- ⚠️ WARNING: Omitting WHERE deletes EVERY row in the table.
DELETE FROM Employeeinfo WHERE name = 'lam';


-- ============================================================================
-- 7. CREATING & DROPPING A DATABASE (DDL)
-- ============================================================================

-- Creates a separate database named 'sample'.
CREATE DATABASE sample;

-- Switches the active context to 'sample'.
USE sample;

-- Permanently deletes the entire 'sample' database, all tables, and all data.
DROP DATABASE sample;