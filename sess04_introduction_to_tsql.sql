/* This session introduces us to Microsoft's SQL Dialect - Transact SQL (T-SQL and its features) */

-- Switch to the AdventureWorks2022 database
USE AdventureWorks2022;
GO

-- Get the login id of employees whose job title is Design Engineer
SELECT LoginID AS [Login ID]
FROM HumanResources.Employee
WHERE JobTitle LIKE 'Design Engineer';
GO

-- Demonstrate the IN operator
-- Retrieve the person type, title, firstname, and lastname
-- for people whose person type is EM or SC

SELECT PersonType, Title, FirstName, LastName
FROM Person.Person
WHERE PersonType IN ('EM', 'SC');
GO

-- Demonstrate the BETWEEN operator
-- Fetch employees hired between 2010 and 2013

SELECT BusinessEntityID, NationalIDNumber, LoginID, JobTitle, HireDate
FROM HumanResources.Employee
WHERE HireDate BETWEEN '2010-01-01' AND '2013-01-01';
GO

-- Demonstrate the LIKE operator
-- Get departments starting with P

SELECT DepartmentID, Name, GroupName, ModifiedDate
FROM HumanResources.Department
WHERE Name LIKE 'P%';
GO

-- Demonstrate the CONTAINS operator
-- This may fail if Full-Text Search is not enabled

-- SELECT *
-- FROM Person.Address
-- WHERE CONTAINS(AddressLine1, 'Street');

GO

-- ---------------------------------------------------------------
-- Demonstrate Variables and Operators in T-SQL
-- ---------------------------------------------------------------

DECLARE @number INT;

SET @number = 2 + 2 * (4 + (5 - 3));

SELECT @number AS [Answer];
GO

-- ---------------------------------------------------------------
-- Demonstrate built-in T-SQL functions
-- ---------------------------------------------------------------

SELECT GETDATE() AS [Current Date];
GO

SELECT YEAR(GETDATE()) AS [Current Year];
GO

-- Use built-in functions in a query
-- Get sales details with order year and subsequent year

SELECT SalesOrderID,
       CustomerID,
       SalesPersonID,
       TerritoryID,
       YEAR(OrderDate) AS [Order Year],
       YEAR(OrderDate) + 1 AS [Subsequent Year]
FROM Sales.SalesOrderHeader;
GO

-- ---------------------------------------------------------------
-- Demonstrate SQL statement execution flow
-- ---------------------------------------------------------------

SELECT SalesPersonID,
       YEAR(OrderDate) AS [Order Year]
FROM Sales.SalesOrderHeader
WHERE CustomerID = 30084
GROUP BY SalesPersonID, YEAR(OrderDate)
HAVING COUNT(*) > 1
ORDER BY SalesPersonID, [Order Year];
GO