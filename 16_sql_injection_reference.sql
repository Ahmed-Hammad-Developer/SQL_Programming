-- ----------------------------------------------------------------------------- for (Security) and (Pen) tester
-- Example (2): E-commerce Product Page
-- URL:
--   http://exommerce.com/id=125
-- Expected backend query:
--   SELECT * FROM product WHERE id = '125';
-- -----------------------------------------------------------------------------

-- -----------------------------------------------------------------------------
-- Example (3): Injecting a Logical Operator in a URL (OR 1=1)
-- URL:
--   http://www.medstudentlc.com/page.php?id=671%20or%201=1
-- Explanation:
--   - `%20` is URL encoding for a space character.
--   - Decoded URL:
--     page.php?id=671 or 1=1
--   - If the application concatenates user input directly into the query
--     without protection, the query can become:
--     SELECT * FROM pages WHERE id = 671 OR 1=1;
--   - Because `1=1` always evaluates to TRUE, the query may return all rows.
-- -----------------------------------------------------------------------------

-- -----------------------------------------------------------------------------
-- Example (4): Injecting a Single Quote (' -> %27) to Test for Vulnerability
-- URL:
--   http://www.bransonparksandrecreation.com/page.php?id=64%27
-- Explanation:
--   - `%27` is URL encoding for a single quote (`'`).
--   - When concatenated directly into the SQL query:
--     SELECT * FROM pages WHERE id = 64'
--     (or, if wrapped in quotes: SELECT * FROM () WHERE id ='64'')
--   - Result when the exception is NOT handled:
--     Error in SQL Query: SELECT * FROM pages WHERE id = 64'
--     Message: You have an error in your SQL syntax; check the manual that
--              corresponds to your MySQL server version for the right syntax
--              to use near ''' at line 1
--   - Why this is dangerous:
--     Exposing the raw internal exception leaks the database type (MySQL),
--     table/column structure, and query syntax to the attacker—acting as the
--     main door for SQL Injection.
-- -----------------------------------------------------------------------------

-- =============================================================================
-- 5. Google Dork List (Identifying Potential URL Parameters)
-- =============================================================================
/*
  If you see URLs with parameters such as:
    trainers.php?id=
    article.php?ID=
    play_old.php?id=
    declaration_more.php?decl_id=
    Pageid=
    games.php?id=
    newsDetail.php?id=
    staff_id=
    historialeer.php?num=
    product-item.php?id=
    news_view.php?id=
    humor.php?id=
    communique_detail.php?id=
    sem.php3?id=
    opinions.php?id=
    or.php?id=
    pages.php?id=
    chappies.php?id=
    prod_detail.php?id=
    viewphoto.php?id=
    view.php?id=
    website.php?id=
    hosting_info.php?id=
    gery.php?id=
    detail.php?ID=
    publications.php?id=
    Productinfo.php?id=
    releases.php?id=
    ray.php?id=
    produit.php?id=
    pop.php?id=
    shopping.php?id=
    productdetail.php?id=

  Important Note:
    - Seeing these URL patterns does NOT mean all those websites are vulnerable
      to SQL Injection.
    - It simply indicates there may be scope to check whether the site handles
      inputs and exceptions securely.
*/

-- =============================================================================
-- 6. Handling Internal Exceptions
-- =============================================================================
/*
  - Rather than displaying some or all internal exceptions (like the raw MySQL
    syntax error above), which clearly leak internal information about the
    website and open the main door for SQL Injection, a site should handle the
    exception properly.
  - Proper handling:
    Catch the database error on the server side, log the details privately for
    developers, and display a generic, friendly error message or friendly URL
    to the user.
*/

-- =============================================================================
-- 7. Safe Example: Parameterized / Prepared Statement in MySQL
-- =============================================================================

CREATE DATABASE IF NOT EXISTS demo;
USE demo;

DROP TABLE IF EXISTS pages;
CREATE TABLE pages (
    id INT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    content TEXT
);

INSERT INTO pages (id, title, content) VALUES
(64,  'Parks & Recreation', 'Welcome to the park page.'),
(125, 'Product 125',        'Sample e-commerce product.'),
(671, 'Student Portal',     'Medical student resource page.');

-- Using a Prepared Statement prevents SQL Injection:
PREPARE safe_stmt FROM 'SELECT id, title, content FROM pages WHERE id = ?';
SET @page_id = 64;
EXECUTE safe_stmt USING @page_id;
DEALLOCATE PREPARE safe_stmt;

-- Note: Even if an attacker passes a string like "64 OR 1=1" to @page_id,
-- a Prepared Statement treats it strictly as a data value, not executable SQL.

-- =============================================================================
-- Comprehensive Reference (Part 2): Screenshot Analysis, Error Handling,
-- Using ORDER BY to Find Column Count, and Login Bypass Example
-- File: sql_injection_reference-v2_en.sql
-- Note: This file is for educational and documentation purposes only—to
--       understand the vulnerability, how it is identified, and how to prevent it.
-- =============================================================================

-- =============================================================================
-- 1. Safe Site (Handles Exceptions) vs. Vulnerable Site (Exposes Errors)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Part A: Safe Site Example (www.medstudentlc.com)
-- -----------------------------------------------------------------------------
/*
  1) Testing with a Single Quote ('):
     URL tested:
       http://www.medstudentlc.com/page.php?id=671'
     URL-encoded:
       http://www.medstudentlc.com/page.php?id=671%27

     Browser result:
       "This page has been accessed in error.
        Click here to return to home page."

     Analysis:
       The site successfully handled the exception. No internal database
       details were exposed (no server type, table names, or query syntax).

  2) Testing with ORDER BY:
     URL tested:
       http://www.medstudentlc.com/page.php?id=671%20order%20by%201

     Browser result:
       Same friendly error message:
       "This page has been accessed in error.
        Click here to return to home page."

     Analysis:
       The application recognizes invalid input and prevents internal errors
       from leaking, making it much harder for an attacker to gather database
       structure details.
*/

-- -----------------------------------------------------------------------------
-- Part B: Vulnerable Site Example (www.bransonparksandrecreation.com)
-- -----------------------------------------------------------------------------
/*
  1) Testing ORDER BY 8 (finding the number of columns in the query):
     URL tested:
       http://www.bransonparksandrecreation.com/page.php?id=64%20order%20by%208
     Decoded (%20 = space):
       page.php?id=64 order by 8

     Browser result (Unhandled Exception):
       Error in SQL Query: SELECT * FROM gallery WHERE page_id = 64 order by 8
       Message: Unknown column '8' in 'order clause'

     Why this error is dangerous:
       - It leaks the table name: `gallery`
       - It leaks the column name: `page_id`
       - It reveals that column 8 does not exist, meaning the query returns
         fewer than 8 columns.

  2) Testing ORDER BY 4 (narrowing down the column count):
     URL tested:
       http://www.bransonparksandrecreation.com/page.php?id=64 order by 4
       (URL-encoded: page.php?id=64%20order%20by%204)

     How an attacker determines the exact column count with ORDER BY:
       - If `order by 4` loads normally with no error, the column count is >= 4.
       - The attacker continues testing (5, 6, 7...) until hitting
         `Unknown column 'X'`.
       - The highest number that works without an error is the actual number
         of columns in the query.
*/

-- =============================================================================
-- 2. What Else Can an Attacker Do? (Next Steps in SQL Injection)
-- =============================================================================
/*
  Once an attacker confirms a site is vulnerable and determines the column
  count (using ORDER BY), they can escalate to more serious attacks if the site
  is not secured:

  1) Extracting Data with UNION SELECT:
     - After finding the column count, the attacker appends a UNION SELECT:
       SELECT * FROM gallery WHERE page_id = 64 UNION SELECT 1,2,3,4...
     - They see which column values render on the page, then replace them with
       built-in functions such as:
       * `DATABASE()`  -> current database name
       * `VERSION()`   -> MySQL server version
       * `USER()`      -> current database user

  2) Reading Table and Column Names from `information_schema`:
     - In MySQL, `information_schema.tables` lists all tables and
       `information_schema.columns` lists all columns.
     - Illustrative queries:
       SELECT table_name FROM information_schema.tables;
       SELECT column_name FROM information_schema.columns WHERE table_name = 'users';

  3) Dumping Sensitive Data (Data Exfiltration):
     - Reading usernames, passwords, emails, or other sensitive records from
       tables like `users`.

  4) Modifying, Deleting Data, or Disrupting Service:
     - If the database connection has elevated privileges, an attacker may be
       able to alter data (UPDATE), delete records/tables (DELETE/DROP), or
       disrupt the database server.
*/

-- =============================================================================
-- 3. Practical Example: SQL Injection Login Bypass
-- =============================================================================

CREATE DATABASE IF NOT EXISTS demo;
USE demo;

DROP TABLE IF EXISTS users;
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    role VARCHAR(20) DEFAULT 'user'
);

INSERT INTO users (username, password, role) VALUES
('admin', 'SuperSecretAdminPass!', 'admin'),
('ahmed', 'Ahmed1234', 'user');

-- -----------------------------------------------------------------------------
-- (A) Vulnerable Query - Direct String Concatenation
-- -----------------------------------------------------------------------------
-- Suppose the application builds the query unsafely like this:
--   SELECT * FROM users WHERE username = '<input_user>' AND password = '<input_pass>';
--
-- 1. Normal (valid) login:
SELECT * FROM users WHERE username = 'ahmed' AND password = 'Ahmed1234';
-- Result: returns the `ahmed` row.

-- 2. Login bypass attempt using `' OR '1'='1`:
--    Resulting query:
SELECT * FROM users WHERE username = 'admin' AND password = '' OR '1'='1';
-- Result: returns rows (including `admin`) because `'1'='1'` is always TRUE.
--
--    Another example using a comment (`-- ` or `#` in MySQL) to ignore the
--    password check:
SELECT * FROM users WHERE username = 'admin' -- ' AND password = 'wrong_password';
-- Result: MySQL ignores everything after `-- `, logging in as `admin` without
--         a valid password.

-- -----------------------------------------------------------------------------
-- (B) Safe Query - Using Prepared Statements
-- -----------------------------------------------------------------------------
-- The database treats user input strictly as data, never as executable SQL.
-- Note: MySQL Workbench's editor parser can flag PREPARE with:
--       "prepare is not valid at this position, expecting EOF, ';'".
--       Run this block in the mysql CLI or via a driver (PDO / mysqli / JDBC).
-- -----------------------------------------------------------------------------
-- PREPARE login_stmt FROM 'SELECT id, username, role FROM users WHERE username = ? AND password = ?';
-- SET @input_user = 'admin';
-- SET @input_pass = ''' OR ''1''=''1';
-- EXECUTE login_stmt USING @input_user, @input_pass;
-- DEALLOCATE PREPARE login_stmt;

-- Result: 0 rows! (The attack fails because MySQL looks for a literal
--         password matching: ' OR '1'='1)

