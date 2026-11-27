DROP DATABASE IF EXISTS ecommerce_perf_db;
CREATE DATABASE ecommerce_perf_db;
USE ecommerce_perf_db;

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL
);

CREATE TABLE Orders (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATE NOT NULL,
    Category VARCHAR(50) NOT NULL,
    Status VARCHAR(20) NOT NULL,
    TotalAmount DECIMAL(10,2) NOT NULL
);

SET cte_max_recursion_depth = 15000;

INSERT INTO Customers (CustomerID, FullName, City, Email)
WITH RECURSIVE cseq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM cseq WHERE n < 1000
)
SELECT
    n,
    CONCAT('Customer_', n),
    ELT((n % 5) + 1, 'Bengaluru', 'Mumbai', 'Delhi', 'Hyderabad', 'Pune'),
    CONCAT('user', n, '@example.com')
FROM cseq;

INSERT INTO Orders (CustomerID, OrderDate, Category, Status, TotalAmount)
WITH RECURSIVE oseq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM oseq WHERE n < 12000
)
SELECT
    ((n * 7) % 1000) + 1,
    DATE_ADD('2024-01-01', INTERVAL (n % 730) DAY),
    ELT((n % 5) + 1, 'Electronics', 'Clothing', 'Books', 'Home', 'Sports'),
    ELT((n % 4) + 1, 'DELIVERED', 'SHIPPED', 'PENDING', 'CANCELLED'),
    100.00 + ((n * 13) % 9900)
FROM oseq;

SELECT COUNT(*) AS CustomerCount FROM Customers;
SELECT COUNT(*) AS OrderCount FROM Orders;

SET profiling = 1;

EXPLAIN SELECT COUNT(*) FROM Orders WHERE YEAR(OrderDate) = 2025 AND MONTH(OrderDate) = 6;
SELECT COUNT(*) AS SQ1_Result FROM Orders WHERE YEAR(OrderDate) = 2025 AND MONTH(OrderDate) = 6;

EXPLAIN SELECT COUNT(*) FROM Orders WHERE Category LIKE '%Electronics%';
SELECT COUNT(*) AS SQ2_Result FROM Orders WHERE Category LIKE '%Electronics%';

EXPLAIN SELECT c.CustomerID, c.FullName
FROM Customers c
WHERE (SELECT SUM(o.TotalAmount) FROM Orders o WHERE o.CustomerID = c.CustomerID) > 85000;

SELECT c.CustomerID, c.FullName
FROM Customers c
WHERE (SELECT SUM(o.TotalAmount) FROM Orders o WHERE o.CustomerID = c.CustomerID) > 85000
LIMIT 5;

EXPLAIN SELECT COUNT(*) FROM Orders WHERE CustomerID = 42 OR Status = 'CANCELLED';
SELECT COUNT(*) AS SQ4_Result FROM Orders WHERE CustomerID = 42 OR Status = 'CANCELLED';

EXPLAIN SELECT OrderID, CustomerID, TotalAmount
FROM Orders WHERE Status = 'DELIVERED' ORDER BY TotalAmount DESC LIMIT 10;

SELECT OrderID, CustomerID, TotalAmount
FROM Orders WHERE Status = 'DELIVERED' ORDER BY TotalAmount DESC LIMIT 10;

CREATE INDEX idx_orders_date ON Orders(OrderDate);
CREATE INDEX idx_orders_category ON Orders(Category);
CREATE INDEX idx_orders_customer ON Orders(CustomerID);
CREATE INDEX idx_orders_status_amt ON Orders(Status, TotalAmount DESC);

ANALYZE TABLE Customers, Orders;

EXPLAIN SELECT COUNT(*) FROM Orders WHERE OrderDate >= '2025-06-01' AND OrderDate < '2025-07-01';
SELECT COUNT(*) AS OQ1_Result FROM Orders WHERE OrderDate >= '2025-06-01' AND OrderDate < '2025-07-01';

EXPLAIN SELECT COUNT(*) FROM Orders WHERE Category = 'Electronics';
SELECT COUNT(*) AS OQ2_Result FROM Orders WHERE Category = 'Electronics';

EXPLAIN SELECT c.CustomerID, c.FullName
FROM Customers c
JOIN (
    SELECT CustomerID, SUM(TotalAmount) AS TotalSpent
    FROM Orders
    GROUP BY CustomerID
    HAVING TotalSpent > 85000
) o ON c.CustomerID = o.CustomerID;

SELECT c.CustomerID, c.FullName
FROM Customers c
JOIN (
    SELECT CustomerID, SUM(TotalAmount) AS TotalSpent
    FROM Orders
    GROUP BY CustomerID
    HAVING TotalSpent > 85000
) o ON c.CustomerID = o.CustomerID
LIMIT 5;

EXPLAIN SELECT COUNT(*) FROM (
    SELECT OrderID FROM Orders WHERE CustomerID = 42
    UNION
    SELECT OrderID FROM Orders WHERE Status = 'CANCELLED'
) t;

SELECT COUNT(*) AS OQ4_Result FROM (
    SELECT OrderID FROM Orders WHERE CustomerID = 42
    UNION
    SELECT OrderID FROM Orders WHERE Status = 'CANCELLED'
) t;

EXPLAIN SELECT OrderID, CustomerID, TotalAmount
FROM Orders WHERE Status = 'DELIVERED' ORDER BY TotalAmount DESC LIMIT 10;

SELECT OrderID, CustomerID, TotalAmount
FROM Orders WHERE Status = 'DELIVERED' ORDER BY TotalAmount DESC LIMIT 10;

SHOW PROFILES;
