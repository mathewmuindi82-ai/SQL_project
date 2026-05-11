/* Session 09 covers grouping, aggregating data, subqueries, joins, CTEs, merge, pivoting and unpivoting */

-- ============================================================================
-- USE ADVENTUREWORKS DATABASE
-- ============================================================================

USE AdventureWorks2022;
GO

-- ============================================================================
-- GROUP BY
-- ============================================================================

SELECT WorkOrderID,
       SUM(ActualResourceHrs) AS [Hours Per Order]
FROM AdventureWorks2022.Production.WorkOrderRouting
GROUP BY WorkOrderID;
GO

SELECT WorkOrderID,
       SUM(ActualResourceHrs) AS [Hours Per Order]
FROM AdventureWorks2022.Production.WorkOrderRouting
WHERE WorkOrderID < 50
GROUP BY WorkOrderID;
GO

SELECT Class,
       AVG(ListPrice) AS [Average List Price]
FROM AdventureWorks2022.Production.Product
GROUP BY Class;
GO

SELECT [Group],
       SUM(SalesYTD) AS [Total Region Sales]
FROM AdventureWorks2022.Sales.SalesTerritory
WHERE [Group] LIKE 'N%' OR [Group] LIKE 'E%'
GROUP BY [Group];
GO

SELECT [Group],
       CONVERT(DECIMAL(10,2), SUM(SalesYTD)) AS [Total Region Sales]
FROM AdventureWorks2022.Sales.SalesTerritory
GROUP BY [Group]
HAVING SUM(SalesYTD) < 6000000;
GO

SELECT [Name],
       CountryRegionCode,
       SUM(SalesYTD) AS [Total Region Sales]
FROM AdventureWorks2022.Sales.SalesTerritory
WHERE [Name] <> 'Australia'
AND [Name] <> 'Canada'
GROUP BY [Name], CountryRegionCode WITH CUBE;
GO

SELECT [Name],
       CountryRegionCode,
       SUM(SalesYTD) AS [Total Region Sales]
FROM AdventureWorks2022.Sales.SalesTerritory
WHERE [Name] <> 'Australia'
AND [Name] <> 'Canada'
GROUP BY [Name], CountryRegionCode WITH ROLLUP;
GO

-- ============================================================================
-- AGGREGATE FUNCTIONS
-- ============================================================================

SELECT AVG(UnitPrice) AS [Average Unit Price],
       MIN(OrderQty) AS [Minimum Order Quantity],
       MAX(UnitPriceDiscount) AS [Maximum Discount]
FROM AdventureWorks2022.Sales.SalesOrderDetail;
GO

SELECT MIN(OrderDate) AS [Earliest Order],
       MAX(OrderDate) AS [Latest Order]
FROM AdventureWorks2022.Sales.SalesOrderHeader;
GO

-- ============================================================================
-- SUBQUERIES
-- ============================================================================

SELECT DueDate AS [Due Date],
       ShipDate AS [Shipping Date]
FROM AdventureWorks2022.Sales.SalesOrderHeader
WHERE OrderDate =
(
    SELECT MAX(OrderDate)
    FROM AdventureWorks2022.Sales.SalesOrderHeader
);
GO

SELECT FirstName AS [First Name],
       LastName AS [Last Name]
FROM AdventureWorks2022.Person.Person
WHERE BusinessEntityID IN
(
    SELECT BusinessEntityID
    FROM AdventureWorks2022.HumanResources.Employee
    WHERE JobTitle LIKE 'Research and Development Manager'
);
GO

SELECT CONCAT(P.FirstName,' ',P.LastName) AS [Names]
FROM AdventureWorks2022.Person.Person P
WHERE P.BusinessEntityID IN
(
    SELECT SP.BusinessEntityID
    FROM AdventureWorks2022.Sales.SalesPerson SP
    WHERE TerritoryID IN
    (
        SELECT TerritoryID
        FROM AdventureWorks2022.Sales.SalesTerritory
        WHERE [Name] LIKE 'Canada'
    )
);
GO

-- ============================================================================
-- JOINS
-- ============================================================================

SELECT P.FirstName AS [First Name],
       P.LastName AS [Last Name],
       E.JobTitle AS [Job Title]
FROM AdventureWorks2022.Person.Person P
INNER JOIN AdventureWorks2022.HumanResources.Employee E
ON P.BusinessEntityID = E.BusinessEntityID;
GO

SELECT C.CustomerID AS [Customer ID],
       SO.DueDate,
       SO.ShipDate
FROM AdventureWorks2022.Sales.Customer C
LEFT OUTER JOIN AdventureWorks2022.Sales.SalesOrderHeader SO
ON C.CustomerID = SO.CustomerID
AND YEAR(SO.DueDate) < 2012;
GO

SELECT P.Name AS [Product Name],
       S.SalesOrderDetailID AS [Sales Order ID]
FROM AdventureWorks2022.Sales.SalesOrderDetail S
RIGHT OUTER JOIN AdventureWorks2022.Production.Product P
ON S.ProductID = P.ProductID;
GO

SELECT P.Name AS [Product Name],
       S.SalesOrderID AS [Sales Order ID]
FROM AdventureWorks2022.Production.Product P
LEFT OUTER JOIN AdventureWorks2022.Sales.SalesOrderDetail S
ON P.ProductID = S.ProductID;
GO

-- ============================================================================
-- SWITCH TO CUSTOMER DATABASE
-- ============================================================================

USE Cust_db_adse2509;
GO

-- ============================================================================
-- DROP TABLES IF THEY EXIST
-- ============================================================================

DROP TABLE IF EXISTS SterlingEmployee;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS NewProducts;
GO

-- ============================================================================
-- CREATE EMPLOYEE TABLE
-- ============================================================================

CREATE TABLE SterlingEmployee
(
    Emp_ID NVARCHAR(20) NOT NULL PRIMARY KEY,
    Fname NVARCHAR(20) NOT NULL,
    Middle_init NVARCHAR(1),
    Lname NVARCHAR(20) NOT NULL,
    Job_ID INT NOT NULL,
    Job_Level INT NOT NULL,
    Pub_ID NVARCHAR(5) NOT NULL,
    Hire_Date DATETIME NOT NULL,
    Mngr_ID NVARCHAR(20)
);
GO

-- ============================================================================
-- INSERT DATA
-- ============================================================================

INSERT INTO SterlingEmployee
VALUES
('PMA42628M','Paolo','M','Accorti',13,35,'0877','1992-08-27','POK93028M'),
('PSA89086M','Pedro','S','Afonso',14,89,'1389','1990-12-24','POK93028M'),
('ARD36733F','Anabela','R','Domingues',8,100,'0877','1993-01-27',NULL),
('MAS70474F','Margaret','A','Smith',9,78,'1389','1988-09-29',NULL);
GO

SELECT * FROM SterlingEmployee;
GO

-- ============================================================================
-- SELF JOIN
-- ============================================================================

SELECT A.Fname + ' ' + A.Lname AS [Employee Name],
       B.Fname + ' ' + B.Lname AS [Manager Name]
FROM SterlingEmployee A
JOIN SterlingEmployee B
ON A.Mngr_ID = B.Emp_ID
WHERE A.Emp_ID <> B.Emp_ID
ORDER BY [Manager Name];
GO

-- ============================================================================
-- PRODUCTS WITH SAME COLOUR
-- ============================================================================

USE AdventureWorks2022;
GO

SELECT P1.ProductID,
       P1.Color,
       P1.Name,
       P2.ProductID AS [Matching ProductID],
       P2.Name AS [Matching Product Name]
FROM AdventureWorks2022.Production.Product P1
INNER JOIN AdventureWorks2022.Production.Product P2
ON P1.Color = P2.Color
AND P1.ProductID <> P2.ProductID
ORDER BY P1.Color;
GO

-- ============================================================================
-- MERGE
-- ============================================================================

USE Cust_db_adse2509;
GO

CREATE TABLE Products
(
    ProductID INT NOT NULL PRIMARY KEY,
    [Name] NVARCHAR(30) NOT NULL,
    [Type] NVARCHAR(30) NOT NULL,
    PurchaseDate DATE NOT NULL
);

CREATE TABLE NewProducts
(
    ProductID INT NOT NULL PRIMARY KEY,
    [Name] NVARCHAR(30) NOT NULL,
    [Type] NVARCHAR(30) NOT NULL,
    PurchaseDate DATE NOT NULL
);
GO

INSERT INTO Products
VALUES
(101,'Rivets','Hardware','2012-12-01'),
(102,'Nuts','Hardware','2012-12-01');
GO

INSERT INTO NewProducts
VALUES
(102,'Nuts','Hardware','2012-12-01'),
(107,'Rings','Hardware','2013-01-15');
GO

MERGE INTO dbo.Products P1
USING dbo.NewProducts P2
ON P1.ProductID = P2.ProductID

WHEN MATCHED THEN
UPDATE SET
P1.Name = P2.Name,
P1.Type = P2.Type,
P1.PurchaseDate = P2.PurchaseDate

WHEN NOT MATCHED THEN
INSERT(ProductID, Name, Type, PurchaseDate)
VALUES(P2.ProductID, P2.Name, P2.Type, P2.PurchaseDate);
GO

-- ============================================================================
-- CTE
-- ============================================================================

USE AdventureWorks2022;
GO

WITH CTE_OrderYear AS
(
    SELECT YEAR(OrderDate) AS OrderYear,
           CustomerID
    FROM AdventureWorks2022.Sales.SalesOrderHeader
)

SELECT OrderYear,
       COUNT(DISTINCT CustomerID) AS [Number of Customers]
FROM CTE_OrderYear
GROUP BY OrderYear
ORDER BY OrderYear;
GO

-- ============================================================================
-- UNION / UNION ALL / EXCEPT
-- ============================================================================

SELECT ProductID
FROM AdventureWorks2022.Production.Product

UNION

SELECT ProductID
FROM AdventureWorks2022.Sales.SalesOrderDetail;
GO

SELECT ProductID
FROM AdventureWorks2022.Production.Product

UNION ALL

SELECT ProductID
FROM AdventureWorks2022.Sales.SalesOrderDetail;
GO

SELECT ProductID
FROM AdventureWorks2022.Production.Product

EXCEPT

SELECT ProductID
FROM AdventureWorks2022.Sales.SalesOrderDetail;
GO

-- ============================================================================
-- PIVOT
-- ============================================================================

SELECT TOP 5
[Northwest],
[Northeast],
[Central],
[Southwest],
[Southeast]

FROM
(
    SELECT Name, SalesYTD
    FROM AdventureWorks2022.Sales.SalesTerritory
) AS SourceTable

PIVOT
(
    SUM(SalesYTD)
    FOR Name IN ([Northwest],[Northeast],[Central],[Southwest],[Southeast])
) AS PivotTable;
GO