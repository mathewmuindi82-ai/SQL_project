/* Session 08 covers retrieving/fetching/getting data from an SQL Server database,
   working with typed and untyped XML and XML Schemas. */

-- ============================================================================
-- BASIC SELECT STATEMENTS
-- ============================================================================

SELECT LEFT('International',5) AS [First 5 Characters];
GO

SELECT RIGHT('International',7) AS [Last 7 Characters];
GO

SELECT (7 + 5) AS [Sum of 7 and 5];
GO

-- ============================================================================
-- USE ADVENTUREWORKS DATABASE
-- ============================================================================

USE AdventureWorks2022;
GO

-- ============================================================================
-- DISPLAY DATA
-- ============================================================================

SELECT *
FROM HumanResources.Employee;
GO

SELECT *
FROM AdventureWorks2022.HumanResources.Employee;
GO

SELECT LocationID, CostRate
FROM Production.Location;
GO

SELECT [Name], CountryRegionCode
FROM Sales.SalesTerritory;
GO

SELECT [Name] + ' : ' + CountryRegionCode + ' --> ' + [Group]
AS [Country Region and Code]
FROM Sales.SalesTerritory;
GO

-- ============================================================================
-- COLUMN ALIAS
-- ============================================================================

SELECT ModifiedDate AS ChangedDate
FROM Person.Person;
GO

-- ============================================================================
-- CALCULATIONS
-- ============================================================================

SELECT ProductID,
       StandardCost,
       StandardCost * .15 AS [Discount Amount]
FROM Production.ProductCostHistory;
GO

SELECT ProductID,
       CONVERT(DECIMAL(10,2), StandardCost) AS [Standard Cost],
       CONVERT(DECIMAL(10,2), (StandardCost * .15)) AS [Discount Amount],
       CONVERT(DECIMAL(10,2), StandardCost - (StandardCost * .15)) AS [Discounted Price]
FROM Production.ProductCostHistory;
GO

-- ============================================================================
-- DISTINCT / TOP
-- ============================================================================

SELECT StandardCost AS [Standard Cost]
FROM Production.ProductCostHistory;
GO

SELECT DISTINCT StandardCost AS [Standard Cost]
FROM Production.ProductCostHistory;
GO

SELECT DISTINCT TOP 5 StandardCost AS [Standard Cost]
FROM Production.ProductCostHistory;
GO

SELECT DISTINCT TOP 5 StandardCost AS [Standard Cost]
FROM Production.ProductCostHistory
ORDER BY [Standard Cost] DESC;
GO

SELECT DISTINCT TOP 5 StandardCost AS [Standard Cost]
FROM Production.ProductCostHistory
ORDER BY [Standard Cost];
GO

-- ============================================================================
-- SWITCH TO CUSTOMER DATABASE
-- ============================================================================

USE Cust_db_adse2509;
GO

-- ============================================================================
-- CREATE TABLE USING SELECT INTO
-- ============================================================================

DROP TABLE IF EXISTS dbo.ProductName;
GO

SELECT ProductModelID,
       Name
INTO dbo.ProductName
FROM AdventureWorks2022.Production.ProductModel;
GO

SELECT *
FROM dbo.ProductName;
GO

-- ============================================================================
-- FILTERING RECORDS
-- ============================================================================

USE AdventureWorks2022;
GO

SELECT *
FROM Production.ProductCostHistory
WHERE EndDate = '2023-05-29';
GO

SELECT *
FROM HumanResources.Department
WHERE DepartmentID < 10;
GO

SELECT *
FROM Person.Person
WHERE Suffix LIKE 'Jr_';
GO

SELECT Title,
       FirstName,
       LastName
FROM Person.Person
WHERE Title LIKE 'M_.';
GO

SELECT BusinessEntityID,
       CONCAT(FirstName,' ',MiddleName) AS [Firstname and Initial],
       LastName
FROM Person.Person
WHERE LastName LIKE 'B%';
GO

SELECT *
FROM Sales.CurrencyRate
WHERE ToCurrencyCode LIKE 'C[AN][DY]';
GO

SELECT *
FROM Sales.CurrencyRate
WHERE ToCurrencyCode LIKE 'A[^R][^S]';
GO

-- ============================================================================
-- GROUP BY
-- ============================================================================

SELECT WorkOrderID,
       SUM(ActualResourceHrs) AS [Hours Per Order]
FROM Production.WorkOrderRouting
GROUP BY WorkOrderID
ORDER BY [Hours Per Order] DESC;
GO

-- ============================================================================
-- ORDER BY
-- ============================================================================

SELECT *
FROM Sales.SalesTerritory
ORDER BY SalesLastYear;
GO

-- ============================================================================
-- ASSIGNMENTS
-- ============================================================================

SELECT *
FROM Person.Address
WHERE City = 'Bothell';
GO

SELECT *
FROM Person.BusinessEntityAddress
WHERE AddressID > 900
OR AddressTypeID = 5;
GO

-- ============================================================================
-- XML SECTION
-- ============================================================================

USE Cust_db_adse2509;
GO

IF NOT EXISTS
(
    SELECT *
    FROM sys.schemas
    WHERE name = 'Person'
)
BEGIN
    EXEC('CREATE SCHEMA Person');
END
GO

DROP TABLE IF EXISTS Person.PhoneBilling;
GO

CREATE TABLE Person.PhoneBilling
(
    Bill_ID INT PRIMARY KEY,
    MobileNumber BIGINT UNIQUE,
    CallDetails XML
);
GO

INSERT INTO Person.PhoneBilling
VALUES
(
    100,
    9833276605,
    '<info>
        <call>Local</call>
        <duration>45 Minutes</duration>
        <charges>200</charges>
     </info>'
);
GO

SELECT CallDetails
FROM Person.PhoneBilling;
GO

-- ============================================================================
-- XML VARIABLE
-- ============================================================================

DECLARE @xmlVar XML;

SET @xmlVar = '<Employee name="Ciku"/>';

SELECT @xmlVar AS [Contents of xml variable "@xmlVar"];
GO

-- ============================================================================
-- XML SCHEMA
-- ============================================================================

IF NOT EXISTS
(
    SELECT *
    FROM sys.xml_schema_collections
    WHERE name = 'CricketSchemaCollection'
)
BEGIN

EXEC('
CREATE XML SCHEMA COLLECTION CricketSchemaCollection
AS
N''
<xsd:schema xmlns:xsd="http://www.w3.org/2001/XMLSchema">

<xsd:element name="MatchDetails">

<xsd:complexType>
<xsd:sequence>

<xsd:element name="Team" minOccurs="0" maxOccurs="unbounded">

<xsd:complexType>
<xsd:attribute name="country" type="xsd:string"/>
<xsd:attribute name="score" type="xsd:string"/>

</xsd:complexType>
</xsd:element>

</xsd:sequence>
</xsd:complexType>

</xsd:element>

</xsd:schema>''
');

END
GO

-- ============================================================================
-- CREATE XML TABLE
-- ============================================================================

IF OBJECT_ID('dbo.CricketTeam', 'U') IS NULL
BEGIN

CREATE TABLE CricketTeam
(
    TeamID INT IDENTITY NOT NULL,
    TeamInfo XML(CricketSchemaCollection)
);

END
GO

-- ============================================================================
-- INSERT XML DATA
-- ============================================================================

INSERT INTO CricketTeam (TeamInfo)
VALUES
(
'
<MatchDetails>
    <Team country="Australia" score="355"></Team>
    <Team country="Zimbabwe" score="475"></Team>
    <Team country="England" score="200"></Team>
</MatchDetails>
'
);
GO

-- ============================================================================
-- TYPED XML VARIABLE
-- ============================================================================

DECLARE @team XML(CricketSchemaCollection);

SET @team =
'
<MatchDetails>
    <Team country="Australia"></Team>
</MatchDetails>
';

SELECT @team AS Team;
GO

-- ============================================================================
-- XML METHODS
-- ============================================================================

SELECT TeamID
FROM CricketTeam
WHERE TeamInfo.exist('/MatchDetails/Team') = 1;
GO

SELECT TeamInfo.query('/MatchDetails/Team') AS Info
FROM CricketTeam;
GO

SELECT TeamInfo.value('(/MatchDetails/Team/@score)[1]', 'VARCHAR(20)') AS Score
FROM CricketTeam
WHERE TeamID = 1;
GO