USE FinancialTransactionsDB;


--- JOIN — Transaction with Account Details ---

SELECT
    ft.TransactionID,
    ft.TransactionDate,
    ft.TransactionAmount,
    ft.TransactionType,
    ft.TransactionChannel,
    ft.Status,
    da.AccountType,
    da.Balance
FROM FactTransaction ft
INNER JOIN DimAccount da ON ft.AccountID = da.AccountID
LIMIT 10;

--- JOIN 3 Tables — Add Customer Details ---

SELECT
    ft.TransactionID,
    ft.TransactionDate,
    ft.TransactionAmount,
    ft.TransactionType,
    dc.FullName,
    dc.Region,
    dc.Gender,
    da.AccountType
FROM FactTransaction ft
INNER JOIN DimAccount  da ON ft.AccountID  = da.AccountID
INNER JOIN DimCustomer dc ON da.CustomerID = dc.CustomerID
LIMIT 10;

--- JOIN 5 Tables — Add Product Details ---

SELECT
    ft.TransactionID,
    ft.TransactionDate,
    ft.TransactionAmount,
    ft.TransactionType,
    ft.TransactionChannel,
    dc.FullName        AS CustomerName,
    dc.Region,
    da.AccountType,
    dp.ProductName,
    psc.ProductSubCategoryName,
    pc.ProductCategoryName
FROM FactTransaction ft
INNER JOIN DimAccount            da  ON ft.AccountID           = da.AccountID
INNER JOIN DimCustomer           dc  ON da.CustomerID          = dc.CustomerID
LEFT  JOIN DimProduct            dp  ON ft.ProductID           = dp.ProductID
LEFT  JOIN DimProductSubCategory psc ON dp.ProductSubcategoryID = psc.ProductSubCategoryID
LEFT  JOIN DimProductCategory    pc  ON psc.ProductCategoryID  = pc.ProductCategoryID
LIMIT 10;


--- Create Master View — All 6 Tables Together ---

CREATE VIEW vw_TransactionMaster AS
SELECT
    ft.TransactionID,
    ft.TransactionDate,
    ft.TransactionAmount,
    ft.TransactionType,
    ft.TransactionChannel,
    ft.Status,
    da.AccountID,
    da.AccountType,
    da.Balance          AS AccountBalance,
    dc.CustomerID,
    dc.FullName         AS CustomerName,
    dc.Gender,
    dc.Region,
    dc.Status           AS CustomerStatus,
    dp.ProductID,
    dp.ProductName,
    psc.ProductSubCategoryName,
    pc.ProductCategoryName
FROM FactTransaction ft
INNER JOIN DimAccount            da  ON ft.AccountID           = da.AccountID
INNER JOIN DimCustomer           dc  ON da.CustomerID          = dc.CustomerID
LEFT  JOIN DimProduct            dp  ON ft.ProductID           = dp.ProductID
LEFT  JOIN DimProductSubCategory psc ON dp.ProductSubcategoryID = psc.ProductSubCategoryID
LEFT  JOIN DimProductCategory    pc  ON psc.ProductCategoryID  = pc.ProductCategoryID;

 --- Test the Master View ---
 SELECT * FROM vw_TransactionMaster;
 
 
 ---- Check Distinct Customers in the View ----
 SELECT 
    COUNT(DISTINCT CustomerName) AS Total_Customers,
    COUNT(DISTINCT AccountType)  AS Total_AccountTypes,
    COUNT(DISTINCT Region)       AS Total_Regions,
    COUNT(*)                     AS Total_Transactions
FROM vw_TransactionMaster;


