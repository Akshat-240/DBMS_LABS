DROP DATABASE IF EXISTS sales_norm_db;
CREATE DATABASE sales_norm_db;
USE sales_norm_db;

CREATE TABLE Sales_UNF (
    OrderID INT,
    OrderDate DATE,
    CustomerID INT,
    CustomerName VARCHAR(100),
    CustomerCity VARCHAR(50),
    Items VARCHAR(255),
    TotalAmount DECIMAL(10,2)
);

INSERT INTO Sales_UNF VALUES
(101, '2026-01-10', 1, 'Aarav Sharma', 'Bengaluru', 'Laptop(1), Mouse(2)', 77000.00),
(102, '2026-01-11', 2, 'Priya Singh', 'Mumbai', 'Keyboard(1), Mouse(1)', 3500.00),
(103, '2026-01-12', 1, 'Aarav Sharma', 'Bengaluru', 'Monitor(2)', 30000.00);

SELECT * FROM Sales_UNF;

CREATE TABLE Sales_1NF (
    OrderID INT,
    ProductID INT,
    OrderDate DATE,
    CustomerID INT,
    CustomerName VARCHAR(100),
    CustomerCity VARCHAR(50),
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    UnitPrice DECIMAL(10,2),
    SupplierID INT,
    SupplierName VARCHAR(100),
    Quantity INT,
    PRIMARY KEY (OrderID, ProductID)
);

INSERT INTO Sales_1NF VALUES
(101, 501, '2026-01-10', 1, 'Aarav Sharma', 'Bengaluru', 'Laptop', 'Electronics', 75000.00, 10, 'TechCorp', 1),
(101, 502, '2026-01-10', 1, 'Aarav Sharma', 'Bengaluru', 'Mouse', 'Accessories', 1000.00, 11, 'PeriSupply', 2),
(102, 503, '2026-01-11', 2, 'Priya Singh', 'Mumbai', 'Keyboard', 'Accessories', 2500.00, 11, 'PeriSupply', 1),
(102, 502, '2026-01-11', 2, 'Priya Singh', 'Mumbai', 'Mouse', 'Accessories', 1000.00, 11, 'PeriSupply', 1),
(103, 504, '2026-01-12', 1, 'Aarav Sharma', 'Bengaluru', 'Monitor', 'Electronics', 15000.00, 10, 'TechCorp', 2);

SELECT * FROM Sales_1NF;

CREATE TABLE Orders_2NF (
    OrderID INT PRIMARY KEY,
    OrderDate DATE NOT NULL,
    CustomerID INT NOT NULL,
    CustomerName VARCHAR(100) NOT NULL,
    CustomerCity VARCHAR(50) NOT NULL
);

CREATE TABLE Products_2NF (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Category VARCHAR(50) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    SupplierID INT NOT NULL,
    SupplierName VARCHAR(100) NOT NULL
);

CREATE TABLE OrderItems_2NF (
    OrderID INT,
    ProductID INT,
    Quantity INT NOT NULL,
    PRIMARY KEY (OrderID, ProductID),
    FOREIGN KEY (OrderID) REFERENCES Orders_2NF(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products_2NF(ProductID)
);

INSERT INTO Orders_2NF
SELECT DISTINCT OrderID, OrderDate, CustomerID, CustomerName, CustomerCity FROM Sales_1NF;

INSERT INTO Products_2NF
SELECT DISTINCT ProductID, ProductName, Category, UnitPrice, SupplierID, SupplierName FROM Sales_1NF;

INSERT INTO OrderItems_2NF
SELECT OrderID, ProductID, Quantity FROM Sales_1NF;

CREATE TABLE Customers_3NF (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    CustomerCity VARCHAR(50) NOT NULL
);

CREATE TABLE Suppliers_3NF (
    SupplierID INT PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL
);

CREATE TABLE Orders_3NF (
    OrderID INT PRIMARY KEY,
    OrderDate DATE NOT NULL,
    CustomerID INT NOT NULL,
    FOREIGN KEY (CustomerID) REFERENCES Customers_3NF(CustomerID)
);

CREATE TABLE Products_3NF (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Category VARCHAR(50) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    SupplierID INT NOT NULL,
    FOREIGN KEY (SupplierID) REFERENCES Suppliers_3NF(SupplierID)
);

CREATE TABLE OrderItems_3NF (
    OrderID INT,
    ProductID INT,
    Quantity INT NOT NULL,
    PRIMARY KEY (OrderID, ProductID),
    FOREIGN KEY (OrderID) REFERENCES Orders_3NF(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products_3NF(ProductID)
);

INSERT INTO Customers_3NF
SELECT DISTINCT CustomerID, CustomerName, CustomerCity FROM Orders_2NF;

INSERT INTO Suppliers_3NF
SELECT DISTINCT SupplierID, SupplierName FROM Products_2NF;

INSERT INTO Orders_3NF
SELECT OrderID, OrderDate, CustomerID FROM Orders_2NF;

INSERT INTO Products_3NF
SELECT ProductID, ProductName, Category, UnitPrice, SupplierID FROM Products_2NF;

INSERT INTO OrderItems_3NF
SELECT OrderID, ProductID, Quantity FROM OrderItems_2NF;

CREATE TABLE SalesRep_3NF (
    CustomerID INT,
    Category VARCHAR(50),
    SalesRepID INT,
    PRIMARY KEY (CustomerID, Category)
);

INSERT INTO SalesRep_3NF VALUES
(1, 'Electronics', 201),
(1, 'Accessories', 202),
(2, 'Accessories', 202);

CREATE TABLE SalesRep_Category_BCNF (
    SalesRepID INT PRIMARY KEY,
    Category VARCHAR(50) NOT NULL
);

CREATE TABLE Customer_SalesRep_BCNF (
    CustomerID INT,
    SalesRepID INT,
    PRIMARY KEY (CustomerID, SalesRepID),
    FOREIGN KEY (SalesRepID) REFERENCES SalesRep_Category_BCNF(SalesRepID)
);

INSERT INTO SalesRep_Category_BCNF
SELECT DISTINCT SalesRepID, Category FROM SalesRep_3NF;

INSERT INTO Customer_SalesRep_BCNF
SELECT CustomerID, SalesRepID FROM SalesRep_3NF;

SELECT
    (SELECT COUNT(*) FROM Sales_1NF) AS Original_1NF_Rows,
    (SELECT COUNT(*)
     FROM OrderItems_3NF oi
     JOIN Orders_3NF o ON oi.OrderID = o.OrderID
     JOIN Customers_3NF c ON o.CustomerID = c.CustomerID
     JOIN Products_3NF p ON oi.ProductID = p.ProductID
     JOIN Suppliers_3NF s ON p.SupplierID = s.SupplierID) AS Reconstructed_3NF_Rows;

SELECT o.OrderID, p.ProductID, o.OrderDate, c.CustomerID, c.CustomerName, c.CustomerCity,
       p.ProductName, p.Category, p.UnitPrice, s.SupplierID, s.SupplierName, oi.Quantity
FROM OrderItems_3NF oi
JOIN Orders_3NF o ON oi.OrderID = o.OrderID
JOIN Customers_3NF c ON o.CustomerID = c.CustomerID
JOIN Products_3NF p ON oi.ProductID = p.ProductID
JOIN Suppliers_3NF s ON p.SupplierID = s.SupplierID
WHERE NOT EXISTS (
    SELECT 1 FROM Sales_1NF s1
    WHERE s1.OrderID = o.OrderID AND s1.ProductID = p.ProductID
      AND s1.Quantity = oi.Quantity AND s1.CustomerName = c.CustomerName
      AND s1.SupplierName = s.SupplierName
);

SELECT 'FD: CustomerID -> CustomerName, CustomerCity' AS Dependency,
       COUNT(*) AS Violations
FROM (SELECT CustomerID FROM Customers_3NF GROUP BY CustomerID HAVING COUNT(*) > 1) t
UNION ALL
SELECT 'FD: SupplierID -> SupplierName',
       COUNT(*)
FROM (SELECT SupplierID FROM Suppliers_3NF GROUP BY SupplierID HAVING COUNT(*) > 1) t
UNION ALL
SELECT 'FD: OrderID -> OrderDate, CustomerID',
       COUNT(*)
FROM (SELECT OrderID FROM Orders_3NF GROUP BY OrderID HAVING COUNT(*) > 1) t
UNION ALL
SELECT 'FD: ProductID -> ProductName, Category, UnitPrice, SupplierID',
       COUNT(*)
FROM (SELECT ProductID FROM Products_3NF GROUP BY ProductID HAVING COUNT(*) > 1) t
UNION ALL
SELECT 'FD: SalesRepID -> Category (BCNF)',
       COUNT(*)
FROM (SELECT SalesRepID FROM SalesRep_Category_BCNF GROUP BY SalesRepID HAVING COUNT(*) > 1) t;
