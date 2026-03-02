USE FinancialTransactionsDB;

--- Total Transactions by Channel ----

SELECT
    TransactionChannel,
    COUNT(*)                        AS Total_Transactions,
    SUM(ABS(TransactionAmount))     AS Total_Volume,
    AVG(ABS(TransactionAmount))     AS Avg_Transaction_Value
FROM FactTransaction
GROUP BY TransactionChannel
ORDER BY Total_Volume DESC;


 ---- Total Transactions by Status ----
 
 SELECT
    Status,
    COUNT(*)                    AS Total_Transactions,
    SUM(ABS(TransactionAmount)) AS Total_Amount,
    ROUND(COUNT(*) * 100.0 / 
    (SELECT COUNT(*) FROM FactTransaction), 2) AS Percentage
FROM FactTransaction
GROUP BY Status
ORDER BY Total_Transactions DESC;



---- Revenue by Product Category ----

SELECT
    pc.ProductCategoryName,
    COUNT(ft.TransactionID)         AS Transaction_Count,
    SUM(ABS(ft.TransactionAmount))  AS Total_Amount,
    AVG(ABS(ft.TransactionAmount))  AS Avg_Amount
FROM FactTransaction ft
JOIN DimProduct            dp  ON ft.ProductID            = dp.ProductID
JOIN DimProductSubCategory psc ON dp.ProductSubcategoryID = psc.ProductSubCategoryID
JOIN DimProductCategory    pc  ON psc.ProductCategoryID   = pc.ProductCategoryID
WHERE ft.Status = 'Success'
GROUP BY pc.ProductCategoryName
ORDER BY Total_Amount DESC;


---- Monthly Transaction Trend ----

SELECT
    YEAR(TransactionDate)              AS Year,
    MONTH(TransactionDate)             AS Month,
    COUNT(*)                           AS Total_Transactions,
    SUM(ABS(TransactionAmount))        AS Monthly_Volume,
    AVG(ABS(TransactionAmount))        AS Avg_Value
FROM FactTransaction
WHERE Status = 'Success'
GROUP BY YEAR(TransactionDate), MONTH(TransactionDate)
ORDER BY Year, Month;


--- Revenue by Region ---

SELECT
    dc.Region,
    COUNT(DISTINCT dc.CustomerID)      AS Total_Customers,
    COUNT(ft.TransactionID)            AS Total_Transactions,
    SUM(ABS(ft.TransactionAmount))     AS Total_Volume,
    AVG(ABS(ft.TransactionAmount))     AS Avg_Txn_Value
FROM FactTransaction ft
JOIN DimAccount  da ON ft.AccountID  = da.AccountID
JOIN DimCustomer dc ON da.CustomerID = dc.CustomerID
WHERE ft.Status = 'Success'
GROUP BY dc.Region
ORDER BY Total_Volume DESC;


---- Revenue by Account Type ----
SELECT
    da.AccountType,
    COUNT(DISTINCT da.AccountID)       AS Total_Accounts,
    COUNT(ft.TransactionID)            AS Total_Transactions,
    SUM(ABS(ft.TransactionAmount))     AS Total_Volume,
    AVG(da.Balance)                    AS Avg_Balance
FROM DimAccount da
LEFT JOIN FactTransaction ft ON da.AccountID = ft.AccountID
AND ft.Status = 'Success'
GROUP BY da.AccountType
ORDER BY Total_Volume DESC;


---- Executive KPI Summary ----

SELECT
    COUNT(DISTINCT ft.TransactionID)        AS Total_Transactions,
    COUNT(DISTINCT da.CustomerID)           AS Total_Customers,
    COUNT(DISTINCT da.AccountID)            AS Total_Accounts,
    ROUND(SUM(ABS(ft.TransactionAmount)),2) AS Gross_Volume,
    ROUND(AVG(ABS(ft.TransactionAmount)),2) AS Avg_Txn_Value,
    SUM(CASE WHEN ft.Status='Success'
        THEN ABS(ft.TransactionAmount) ELSE 0 END) AS Successful_Volume,
    SUM(CASE WHEN ft.Status='Failed'
        THEN ABS(ft.TransactionAmount) ELSE 0 END) AS Failed_Volume,
    ROUND(SUM(CASE WHEN ft.Status='Failed' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2)              AS Failure_Rate_Pct
FROM FactTransaction ft
JOIN DimAccount da ON ft.AccountID = da.AccountID;

