-- DATABASE CREATION
CREATE DATABASE FinancialTransactionsDB;
USE FinancialTransactionsDB;

--- TABLE CREATION ---

CREATE TABLE DimProductCategory (
    ProductCategoryID   INT PRIMARY KEY,
    ProductCategoryName VARCHAR(50) NOT NULL
);

CREATE TABLE DimProductSubCategory (
    ProductSubCategoryID   INT PRIMARY KEY,
    ProductCategoryID      INT NOT NULL,
    ProductSubCategoryName VARCHAR(50) NOT NULL,
    FOREIGN KEY (ProductCategoryID) REFERENCES DimProductCategory(ProductCategoryID)
);

CREATE TABLE DimProduct (
    ProductID             INT PRIMARY KEY,
    ProductSubcategoryID  INT NOT NULL,
    ProductName           VARCHAR(50) NOT NULL,
    FOREIGN KEY (ProductSubcategoryID) REFERENCES DimProductSubCategory(ProductSubCategoryID)
);

CREATE TABLE DimCustomer (
    CustomerID  INT PRIMARY KEY,
    FullName    VARCHAR(100) NOT NULL,
    DOB         DATE,
    Gender      VARCHAR(10),
    Region      VARCHAR(50),
    Email       VARCHAR(100),
    Status      VARCHAR(10),
    JoinDate    DATE
);

CREATE TABLE DimAccount (
    AccountID      INT PRIMARY KEY,
    CustomerID     INT NOT NULL,
    AccountType    VARCHAR(20),
    OpenDate       DATE,
    ClosedDate     DATE,
    Status         VARCHAR(10),
    RegistrationID INT,
    Balance        DECIMAL(12,2),
    FOREIGN KEY (CustomerID) REFERENCES DimCustomer(CustomerID)
);

CREATE TABLE FactTransaction (
    TransactionID     INT PRIMARY KEY,
    AccountID         INT NOT NULL,
    TransactionDate   DATE,
    TransactionAmount DECIMAL(12,2),
    TransactionType   VARCHAR(10),
    TransactionChannel VARCHAR(20),
    ProductID         INT,
    Status            VARCHAR(20),
    FOREIGN KEY (AccountID) REFERENCES DimAccount(AccountID),
    FOREIGN KEY (ProductID) REFERENCES DimProduct(ProductID)
);


SHOW VARIABLES LIKE 'secure_file_priv';



-- MySQL syntax
--- DimCustomer (with date fix) ---
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimCustomer.csv'
INTO TABLE DimCustomer
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(CustomerID, FullName, @DOB, Gender, Region, Email, Status, @JoinDate)
SET
    DOB = STR_TO_DATE(@DOB, '%d/%m/%Y'),
    JoinDate = STR_TO_DATE(@JoinDate, '%d/%m/%Y');
    
    
--- DimProducctCategory ---
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimProductCategory.csv'
INTO TABLE DimProductCategory
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;


--- DimProductSubCategory ---
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimProductSubCategory.csv'
INTO TABLE DimProductSubCategory
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;


--- DimProduct ---
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Dimproduct.txt'
INTO TABLE DimProduct
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;


--- DimAccount (With Date Fix) ---
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimAccount.csv'
INTO TABLE DimAccount
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(AccountID, CustomerID, AccountType, @OpenDate, @ClosedDate, Status, RegistrationID, Balance)
SET
    OpenDate   = STR_TO_DATE(@OpenDate, '%Y-%m-%d'),
    ClosedDate = IF(@ClosedDate = '', NULL, STR_TO_DATE(@ClosedDate, '%Y-%m-%d'));


--- FactTransaction (With Date Fix) ---
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/FactTransaction.csv'
INTO TABLE FactTransaction
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(TransactionID, AccountID, @TransactionDate, TransactionAmount,
 TransactionType, TransactionChannel, ProductID, Status)
SET
    TransactionDate = STR_TO_DATE(@TransactionDate, '%m/%d/%Y');
    