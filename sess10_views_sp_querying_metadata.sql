/* This session covers working with views, stored procedures and querying database metadata. */

-- Switch to the customer database
USE Cust_db_adse2509;
GO

-- ---------------------------------------------------------------------------
-- Create Product Information View
-- ---------------------------------------------------------------------------

IF OBJECT_ID('vwProductInfo', 'V') IS NOT NULL
DROP VIEW vwProductInfo;
GO

CREATE VIEW vwProductInfo AS
SELECT ProductID AS [Product ID],
       ProductNumber AS [Product Number],
       Name AS [Product Name],
       SafetyStockLevel AS [Safety Stock Level]
FROM AdventureWorks2022.Production.Product;
GO

SELECT * FROM vwProductInfo;
GO

SELECT [Product Name]
FROM vwProductInfo
WHERE [Product Name] LIKE '%Lock%';
GO

-- ---------------------------------------------------------------------------
-- Create Employee Personal Details View
-- ---------------------------------------------------------------------------

IF OBJECT_ID('vwPersonDetails', 'V') IS NOT NULL
DROP VIEW vwPersonDetails;
GO

CREATE VIEW vwPersonDetails AS
SELECT P.Title,
       P.FirstName AS [First Name],
       P.MiddleName AS [Middle Name],
       P.LastName AS [Last Name],
       E.JobTitle AS [Job Title],
       YEAR(GETDATE()) - YEAR(E.BirthDate) AS [Employee Age],
       E.Gender
FROM AdventureWorks2022.Person.Person P
JOIN AdventureWorks2022.HumanResources.Employee E
ON P.BusinessEntityID = E.BusinessEntityID;
GO

SELECT * FROM vwPersonDetails;
GO

-- ---------------------------------------------------------------------------
-- Create Employee Details View using COALESCE
-- ---------------------------------------------------------------------------

IF OBJECT_ID('vwEmpDetails1', 'V') IS NOT NULL
DROP VIEW vwEmpDetails1;
GO

CREATE VIEW vwEmpDetails1 AS
SELECT COALESCE(P.Title,'') AS [Title],
       P.FirstName AS [First Name],
       COALESCE(P.MiddleName,'') AS [Middle Name],
       P.LastName AS [Last Name],
       E.JobTitle AS [Job Title],
       YEAR(GETDATE()) - YEAR(E.BirthDate) AS [Employee Age],
       E.Gender
FROM AdventureWorks2022.Person.Person P
JOIN AdventureWorks2022.HumanResources.Employee E
ON P.BusinessEntityID = E.BusinessEntityID;
GO

SELECT * FROM vwEmpDetails1;
GO

-- ---------------------------------------------------------------------------
-- Drop tables if they already exist
-- ---------------------------------------------------------------------------

DROP TABLE IF EXISTS Employee_Salary_Details;
DROP TABLE IF EXISTS Employee_Personal_Details;
GO

-- ---------------------------------------------------------------------------
-- Create Employee Tables
-- ---------------------------------------------------------------------------

CREATE TABLE Employee_Personal_Details
(
    EmpID INT NOT NULL PRIMARY KEY,
    FirstName NVARCHAR(30) NOT NULL,
    LastName NVARCHAR(30) NOT NULL,
    Address NVARCHAR(30)
);
GO

CREATE TABLE Employee_Salary_Details
(
    EmpID INT NOT NULL PRIMARY KEY,
    Designation NVARCHAR(30) NOT NULL,
    Salary INT NOT NULL,
    FOREIGN KEY (EmpID)
    REFERENCES Employee_Personal_Details(EmpID)
);
GO

-- ---------------------------------------------------------------------------
-- Insert records
-- ---------------------------------------------------------------------------

INSERT INTO Employee_Personal_Details
VALUES
(1, 'Jack', 'Wilson', '24 Park Ave'),
(2, 'Susan', 'Andrews', '12 Hill Road'),
(3, 'John', 'Davidson', 'Nairobi');
GO

INSERT INTO Employee_Salary_Details
VALUES
(1, 'Accountant', 8000),
(2, 'Reviewer', 12000),
(3, 'Admin', 12500);
GO

SELECT * FROM Employee_Personal_Details;
GO

SELECT * FROM Employee_Salary_Details;
GO

-- ---------------------------------------------------------------------------
-- Create Employee Details View
-- ---------------------------------------------------------------------------

IF OBJECT_ID('vwEmpDetails', 'V') IS NOT NULL
DROP VIEW vwEmpDetails;
GO

CREATE VIEW vwEmpDetails AS
SELECT PD.EmpID AS [Employee ID],
       PD.FirstName,
       PD.LastName,
       SD.Designation,
       SD.Salary
FROM Employee_Personal_Details PD
JOIN Employee_Salary_Details SD
ON PD.EmpID = SD.EmpID;
GO

SELECT * FROM vwEmpDetails;
GO

-- ---------------------------------------------------------------------------
-- This insert is intentionally removed because
-- views based on multiple tables are not updatable
-- ---------------------------------------------------------------------------

-- INSERT INTO vwEmpDetails
-- VALUES
-- (2,'Jack','Wilson','Software Developer',160000);

-- ---------------------------------------------------------------------------
-- Create Simple View
-- ---------------------------------------------------------------------------

IF OBJECT_ID('vwEmp_Details', 'V') IS NOT NULL
DROP VIEW vwEmp_Details;
GO

CREATE VIEW vwEmp_Details AS
SELECT EmpID,
       FirstName,
       LastName,
       Address
FROM Employee_Personal_Details;
GO

SELECT * FROM vwEmp_Details;
GO

-- Insert through simple view
INSERT INTO vwEmp_Details
VALUES
(4,'Jack','Wilson','New York');
GO

-- ---------------------------------------------------------------------------
-- Product Details Table
-- ---------------------------------------------------------------------------

DROP TABLE IF EXISTS Product_Details;
GO

CREATE TABLE Product_Details
(
    ProductID INT NOT NULL,
    ProductName NVARCHAR(35) NOT NULL,
    Rate MONEY NOT NULL
);
GO

INSERT INTO Product_Details
VALUES
(5,'DVD Writer',2250.00),
(4,'DVD Writer',1250.00),
(6,'DVD Writer',1250.00),
(2,'External Hard Drive',4250.00),
(3,'External Hard Drive',4250.00);
GO

SELECT * FROM Product_Details;
GO