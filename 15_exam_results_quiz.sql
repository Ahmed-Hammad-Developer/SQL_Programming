-- ============================================================
-- SQL Practice Exercise / Interview Questions - 2
-- Database: demo | File: exam_results_quiz.sql
-- Table: EXAM_RESULTS
-- ============================================================

CREATE DATABASE IF NOT EXISTS demo;
USE demo;

-- ------------------------------------------------------------
-- 1. Create and seed the EXAM_RESULTS table
-- ------------------------------------------------------------
DROP TABLE IF EXISTS EXAM_RESULTS;
CREATE TABLE EXAM_RESULTS (
    STUDENT_ID INT NOT NULL,
    FIRST_NAME VARCHAR(50) NOT NULL,
    LAST_NAME VARCHAR(50) NOT NULL,
    EXAM_ID INT NOT NULL,
    EXAM_SCORE INT NOT NULL
);

INSERT INTO EXAM_RESULTS (STUDENT_ID, FIRST_NAME, LAST_NAME, EXAM_ID, EXAM_SCORE) VALUES
(10, 'LAURA',   'LYNCH',   1,  90),
(10, 'LAURA',   'LYNCH',   2,  85),
(11, 'GRACE',   'BROWN',   1,  78),
(11, 'GRACE',   'BROWN',   2,  72),
(12, 'JAY',     'JACKSON', 1,  95),
(12, 'JAY',     'JACKSON', 2,  92),
(13, 'WILLIAM', 'BISHOP',  1,  70),
(13, 'WILLIAM', 'BISHOP',  2, 100),
(14, 'CHARLES', 'PRADA',   2,  85);

-- ============================================================
-- 2. Questions, Correct Answers, & Detailed Explanations
-- ============================================================

-- ------------------------------------------------------------
-- Q16: What is the result of the following SQL statement:
--      SELECT COUNT(DISTINCT STUDENT_ID) FROM EXAM_RESULTS;
--   a) 3   b) 4   c) 5   d) 6
--
-- Correct Answer: c) 5
-- Explanation:
--   Distinct STUDENT_ID values in EXAM_RESULTS are:
--   10, 11, 12, 13, 14 -> 5 unique students (even though there are 9 rows).
-- ------------------------------------------------------------
SELECT COUNT(DISTINCT STUDENT_ID) FROM EXAM_RESULTS;

-- ------------------------------------------------------------
-- Q17: What SQL statement do we use to find the average exam score
--      for EXAM_ID = 1?
--   a) SELECT AVG(EXAM_SCORE) FROM EXAM_RESULTS;
--   b) SELECT AVG(EXAM_SCORE) FROM EXAM_RESULTS WHERE EXAM_ID = 1;
--   c) SELECT AVG(EXAM_SCORE) FROM EXAM_RESULTS GROUP BY EXAM_ID;
--   d) SELECT COUNT(EXAM_SCORE) FROM EXAM_RESULTS WHERE EXAM_ID = 1;
--
-- Correct Answer: b) SELECT AVG(EXAM_SCORE) FROM EXAM_RESULTS WHERE EXAM_ID = 1;
-- Explanation:
--   WHERE EXAM_ID = 1 filters to exam 1 before computing AVG(EXAM_SCORE).
--   - (a) averages across all exams (1 and 2).
--   - (c) returns two rows (one per EXAM_ID) instead of filtering to 1.
--   - (d) counts rows instead of calculating the average.
-- ------------------------------------------------------------
SELECT AVG(EXAM_SCORE) FROM EXAM_RESULTS WHERE EXAM_ID = 1;

-- ------------------------------------------------------------
-- Q18: Which SQL statement do we use to find out how many students
--      took each exam?
--   a) SELECT COUNT(DISTINCT Stduetn_ID) FROM EXAM_RESULTS GROUP BY EXAM_ID;
--   b) SELECT EXAM_ID, MAX(STUDENT_ID) FROM EXAM_RESULTS GROUP BY EXAM_ID;
--   c) SELECT EXAM_ID, COUNT(DISTINCT STUDENT_ID) FROM EXAM_RESULTS GROUP BY EXAM_ID;
--   d) SELECT EXAM_ID, MIN(STUDENT_ID) FROM EXAM_RESULTS GROUP BY EXAM_ID;
--
-- Correct Answer: c) SELECT EXAM_ID, COUNT(DISTINCT STUDENT_ID) FROM EXAM_RESULTS GROUP BY EXAM_ID;
-- Explanation:
--   GROUP BY EXAM_ID groups rows per exam, and COUNT(DISTINCT STUDENT_ID)
--   counts unique students per exam.
--   - (a) has a typo ("Stduetn_ID") and omits EXAM_ID in SELECT.
--   - (b) and (d) return max/min IDs, not counts.
-- ------------------------------------------------------------
SELECT EXAM_ID, COUNT(DISTINCT STUDENT_ID) FROM EXAM_RESULTS GROUP BY EXAM_ID;

-- ------------------------------------------------------------
-- Q19: What SQL statement do we use to print out the record of all
--      students whose last name starts with 'L'?
--   a) SELECT * FROM EXAM_RESULTS WHERE LAST_NAME LIKE 'L%';
--   b) SELECT * FROM EXAM_RESULTS WHERE LAST_NAME LIKE 'L';
--   c) SELECT * FROM EXAM_RESULTS WHERE LAST_NAME = 'L';
--   d) SELECT * FROM EXAM_RESULTS WHERE LAST_NAME <> 'L';
--
-- Correct Answer: a) SELECT * FROM EXAM_RESULTS WHERE LAST_NAME LIKE 'L%';
-- Explanation:
--   'L%' matches any string starting with 'L' (here, LYNCH).
--   - (b) and (c) only match an exact value equal to 'L'.
--   - (d) returns everything NOT equal to 'L'.
-- ------------------------------------------------------------
SELECT * FROM EXAM_RESULTS WHERE LAST_NAME LIKE 'L%';

-- ------------------------------------------------------------
-- Q20: What is the result of the following SQL statement:
--      SELECT MAX(EXAM_SCORE) FROM EXAM_RESULTS
--      WHERE EXAM_ID = 1 AND FIRST_NAME LIKE '%E%';
--   a) 90   b) 85   c) 100   d) 78
--
-- Correct Answer: d) 78
-- Explanation:
--   Matching rows for EXAM_ID = 1 and FIRST_NAME LIKE '%E%':
--   - (11, GRACE, BROWN, 1, 78) -> 'GRACE' contains 'E'
--   - (13, WILLIAM, BISHOP, 1, 70) -> 'WILLIAM' has no 'E'
--   - (10, LAURA, LYNCH, 1, 90) -> 'LAURA' has no 'E'
--   - (12, JAY, JACKSON, 1, 95) -> 'JAY' has no 'E'
--   MAX(EXAM_SCORE) is 78.
-- ------------------------------------------------------------
SELECT MAX(EXAM_SCORE) FROM EXAM_RESULTS WHERE EXAM_ID = 1 AND FIRST_NAME LIKE '%E%';

-- ------------------------------------------------------------
-- Q21: What SQL statement do we use to print out the records of all
--      students whose first name or last name ends in 'A'?
--   a) SELECT * FROM EXAM_RESULTS WHERE FIRST_NAME LIKE '%A' OR LAST_NAME LIKE '%A';
--   b) SELECT * FROM EXAM_RESULTS WHERE FIRST_NAME LIKE 'A' OR LAST_NAME LIKE 'A';
--   c) SELECT * FROM EXAM_RESULTS WHERE FIRST_NAME LIKE 'A%' OR LAST_NAME LIKE 'A%';
--   d) SELECT * FROM EXAM_RESULTS WHERE FIRST_NAME LIKE '%A%' OR LAST_NAME LIKE '%A%';
--
-- Correct Answer: a) SELECT * FROM EXAM_RESULTS WHERE FIRST_NAME LIKE '%A' OR LAST_NAME LIKE '%A';
-- Explanation:
--   '%A' matches strings ending with 'A' (e.g., LAURA, PRADA), combined with OR.
--   - (b) checks exact equality to 'A'.
--   - (c) checks starting with 'A'.
--   - (d) checks containing 'A' anywhere (which would also match GRACE).
-- ------------------------------------------------------------
SELECT * FROM EXAM_RESULTS WHERE FIRST_NAME LIKE '%A' OR LAST_NAME LIKE '%A';

-- ------------------------------------------------------------
-- Q22: What SQL statement do we use to find the name of all students
--      who scored better than 90 on the second exam (EXAM_ID = 2)?
--   a) SELECT FIRST_NAME, LAST_NAME FROM EXAM_RESULTS WHERE EXAM_ID = 2 OR Exam_SCORE > 90;
--   b) SELECT FIRST_NAME, LAST_NAME FROM EXAM_RESULTS WHERE EXAM_ID = 2 AND Exam_SCORE > 90;
--   c) SELECT FIRST_NAME, LAST_NAME FROM EXAM_RESULTS WHERE Exam_SCORE > 90;
--   d) SELECT FIRST_NAME, LAST_NAME FROM EXAM_RESULTS WHERE EXAM_ID = 2 HAVING Exam_SCORE > 90;
--
-- Correct Answer: b) SELECT FIRST_NAME, LAST_NAME FROM EXAM_RESULTS WHERE EXAM_ID = 2 AND Exam_SCORE > 90;
-- Explanation:
--   Both conditions must hold at the same time (AND): EXAM_ID = 2 and EXAM_SCORE > 90.
--   - (a) uses OR, which returns all exam 2 rows and any score > 90 from exam 1.
--   - (c) omits the exam filter.
--   - (d) uses HAVING without GROUP BY.
-- ------------------------------------------------------------
SELECT FIRST_NAME, LAST_NAME FROM EXAM_RESULTS WHERE EXAM_ID = 2 AND EXAM_SCORE > 90;

-- ------------------------------------------------------------
-- Q23: What SQL statement do we use to find the name of all students
--      who scored better than 180 on all the Exams?
--   a) SELECT FIRST_NAME, LAST_NAME, SUM(EXAM_SCORE) FROM EXAM_RESULTS GROUP BY FIRST_NAME, LAST_NAME;
--   b) SELECT FIRST_NAME, LAST_NAME, SUM(EXAM_SCORE) FROM EXAM_RESULTS HAVING SUM(EXAM_SCORE) > 180;
--   c) SELECT FIRST_NAME, LAST_NAME, SUM(EXAM_SCORE) FROM EXAM_RESULTS GROUP BY FIRST_NAME, LAST_NAME HAVING SUM(EXAM_SCORE) > 180;
--   d) SELECT FIRST_NAME, LAST_NAME, SUM(EXAM_SCORE) FROM EXAM_RESULTS WHERE EXAM_SCORE > 180 GROUP BY FIRST_NAME, LAST_NAME;
--
-- Correct Answer: c) SELECT FIRST_NAME, LAST_NAME, SUM(EXAM_SCORE) FROM EXAM_RESULTS GROUP BY FIRST_NAME, LAST_NAME HAVING SUM(EXAM_SCORE) > 180;
-- Explanation:
--   Totals per student require GROUP BY FIRST_NAME, LAST_NAME, and filtering
--   the aggregated sum requires HAVING SUM(EXAM_SCORE) > 180.
--   - (a) has no filter.
--   - (b) uses HAVING without GROUP BY.
--   - (d) filters individual scores > 180 in WHERE (none exist).
-- ------------------------------------------------------------
SELECT FIRST_NAME, LAST_NAME, SUM(EXAM_SCORE)
FROM EXAM_RESULTS
GROUP BY FIRST_NAME, LAST_NAME
HAVING SUM(EXAM_SCORE) > 180;

-- ------------------------------------------------------------
-- Q24: How many records does the following SQL statement generate?
--      SELECT * FROM EXAM_RESULTS WHERE LAST_NAME LIKE '%N%' AND EXAM_SCORE > 88;
--   a) 4   b) 3   c) 1   d) No Result
--
-- Correct Answer: c) 1
-- Explanation:
--   Rows with LAST_NAME LIKE '%N%' (LYNCH, BROWN, JACKSON) and EXAM_SCORE > 88:
--   - (10, LAURA, LYNCH, 1, 90)   -> YES (90 > 88)
--   - (10, LAURA, LYNCH, 2, 85)   -> NO
--   - (11, GRACE, BROWN, 1, 78)   -> NO
--   - (11, GRACE, BROWN, 2, 72)   -> NO
--   - (12, JAY, JACKSON, 1, 95) -> NOTE: 'JACKSON' has no 'N' (C-K-S-O-N).
--   Total matching rows: 1.
-- ------------------------------------------------------------
SELECT * FROM EXAM_RESULTS WHERE LAST_NAME LIKE '%N%' AND EXAM_SCORE > 88;

-- ------------------------------------------------------------
-- Q25: How many records does the following SQL statement return?
--      SELECT * FROM EXAM_RESULTS WHERE STUDENT_ID <= 12 AND EXAM_SCORE > 85;
--   a) 5   b) 4   c) 3   d) 2
--
-- Correct Answer: c) 3
-- Explanation:
--   Rows with STUDENT_ID <= 12 (students 10, 11, 12) and EXAM_SCORE > 85:
--   - (10, LAURA, LYNCH, 1, 90)   -> YES
--   - (10, LAURA, LYNCH, 2, 85)   -> NO (not strictly > 85)
--   - (12, JAY, JACKSON, 1, 95) -> YES
--   - (12, JAY, JACKSON, 2, 92) -> YES
--   Total matching rows: 3.
-- ------------------------------------------------------------
SELECT * FROM EXAM_RESULTS WHERE STUDENT_ID <= 12 AND EXAM_SCORE > 85;