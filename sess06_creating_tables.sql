/* Session 06 covers how to create, modify and delete (drop) tables and their columns in SQL Server. */

-- Switch to the database
USE Cust_db_adse2509;
GO

-- Delete old tables if they already exist
DROP TABLE IF EXISTS dbo.Customer_1;
DROP TABLE IF EXISTS dbo.Buddies;
DROP TABLE IF EXISTS dbo.StoreProduct;
DROP TABLE IF EXISTS dbo.Person_Identity;
DROP TABLE IF EXISTS dbo.EMP_CellularPhone;
GO

-- Create Customer table
CREATE TABLE dbo.Customer_1
(
    Customer_ID_Number NUMERIC(10,0) NOT NULL,
    Customer_Name VARCHAR(55) NOT NULL
);
GO

-- Modify existing column
ALTER TABLE dbo.Customer_1
ALTER COLUMN Customer_ID_Number NUMERIC(12,0) NOT NULL;
GO

-- Add a new column
ALTER TABLE dbo.Customer_1
ADD Customer_contact VARCHAR(10);
GO

-- Remove the column
ALTER TABLE dbo.Customer_1
DROP COLUMN Customer_contact;
GO

-- Create and drop dummy table
CREATE TABLE dummyTable
(
    field1 NVARCHAR(10) NOT NULL
);
GO

DROP TABLE dummyTable;
GO

-- Create Buddies table
CREATE TABLE dbo.Buddies
(
    Buddy_Number NUMERIC(12,0) NOT NULL PRIMARY KEY,
    Buddy_Name VARCHAR(150) NOT NULL,
    Buddy_Nickname VARCHAR(50)
);
GO

-- Insert records
INSERT INTO Buddies
(Buddy_Number, Buddy_Name, Buddy_Nickname)
VALUES
(101, 'Richard Parker', 'Richy'),
(102, 'Mary Susan', 'Sue'),
(103, 'John Davidson', 'Davy');
GO

-- Display records
SELECT * FROM Buddies;
GO

-- Update records
UPDATE Buddies
SET Buddy_Nickname = 'Richie'
WHERE Buddy_Number = 101;
GO

-- Delete one record
DELETE FROM Buddies
WHERE Buddy_Number = 103;
GO

-- Truncate table
TRUNCATE TABLE Buddies;
GO

-- Create StoreProduct table
CREATE TABLE StoreProduct
(
    ProductID INT NOT NULL PRIMARY KEY,
    Name NVARCHAR(40) NOT NULL,
    Price MONEY NOT NULL DEFAULT(100)
);
GO

-- Insert record
INSERT INTO StoreProduct
(ProductID, Name)
VALUES
(111, 'Rivets');
GO

-- Display records
SELECT * FROM StoreProduct;
GO

-- Create Person_Identity table
CREATE TABLE Person_Identity
(
    PersonID INT IDENTITY(500,1) NOT NULL PRIMARY KEY,
    MobileNumber BIGINT NOT NULL
);
GO

-- Insert records
INSERT INTO Person_Identity (MobileNumber)
VALUES
(983452201),
(993027754);
GO

-- Display records
SELECT * FROM Person_Identity;
GO

-- Create EMP_CellularPhone table
CREATE TABLE EMP_CellularPhone
(
    PersonID UNIQUEIDENTIFIER DEFAULT NEWID() NOT NULL,
    PersonName NVARCHAR(50) NOT NULL
);
GO

-- Insert records
INSERT INTO EMP_CellularPhone (PersonName)
VALUES
('William Smith'),
('Abigail Mueni');
GO

-- Display records
SELECT * FROM EMP_CellularPhone;
GO