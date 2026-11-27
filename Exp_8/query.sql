DROP DATABASE IF EXISTS bank_tx_db;
CREATE DATABASE bank_tx_db;
USE bank_tx_db;

CREATE TABLE Accounts (
    AccountID INT PRIMARY KEY,
    HolderName VARCHAR(100) NOT NULL,
    Balance DECIMAL(12,2) NOT NULL CHECK (Balance >= 0)
);

CREATE TABLE TxLog (
    LogID INT AUTO_INCREMENT PRIMARY KEY,
    Description VARCHAR(200) NOT NULL,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO Accounts VALUES
(1001, 'Aarav Sharma', 50000.00),
(1002, 'Priya Singh', 30000.00),
(1003, 'Rohan Mehta', 10000.00);

SELECT * FROM Accounts;

BEGIN;
UPDATE Accounts SET Balance = Balance - 5000.00 WHERE AccountID = 1001;
UPDATE Accounts SET Balance = Balance + 5000.00 WHERE AccountID = 1002;
INSERT INTO TxLog (Description) VALUES ('Transfer 5000 from 1001 to 1002');
COMMIT;

SELECT * FROM Accounts;

BEGIN;
UPDATE Accounts SET Balance = Balance - 10000.00 WHERE AccountID = 1003;
ROLLBACK;

SELECT * FROM Accounts;

BEGIN;
UPDATE Accounts SET Balance = Balance + 2000.00 WHERE AccountID = 1001;
INSERT INTO TxLog (Description) VALUES ('Bonus 2000 credited to 1001');
SAVEPOINT sp_bonus;

UPDATE Accounts SET Balance = Balance - 8000.00 WHERE AccountID = 1003;
ROLLBACK TO SAVEPOINT sp_bonus;

COMMIT;

SELECT * FROM Accounts;
SELECT * FROM TxLog;

SHOW VARIABLES LIKE 'transaction_isolation';
