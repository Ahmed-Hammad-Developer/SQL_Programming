-- 1. Create and select the 'demo' database (matches jdbc:mysql://localhost:3306/demo)
CREATE DATABASE IF NOT EXISTS demo;
USE demo;

-- 2. Create the 'credentials' table
CREATE TABLE IF NOT EXISTS credentials (
    scenario VARCHAR(20),
    username VARCHAR(20),
    password VARCHAR(20)
);

-- 3. Insert the test records
INSERT INTO credentials VALUES ('zerobalancecard', 'zerobcc', '1234ee');
INSERT INTO credentials VALUES ('outstbalancecard', 'osbcc', '12344ee');
INSERT INTO credentials VALUES ('rewardscard', 'rcbcc', '122234ee');
INSERT INTO credentials VALUES ('shoppingcard', 'scbcc', '123444ee');
INSERT INTO credentials VALUES ('basiccard', 'bsbcc', '123234ee');

-- 4. Verify all inserted rows (optional)
SELECT * FROM credentials;

-- 5. Query used in your Java JDBC + Selenium script
SELECT * FROM credentials WHERE scenario = 'rewardscard';