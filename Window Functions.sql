USE FinancialTransactionsDB;


--- ROW_NUMBER — Number Every Transaction Per Customer ---

SELECT
    dc.FullName,
    ft.TransactionDate,
    ft.TransactionAmount,
    ft.TransactionChannel,
    ROW_NUMBER() OVER (
        PARTITION BY dc.CustomerID
        ORDER BY ft.TransactionDate
    ) AS Transaction_Number
FROM FactTransaction ft
JOIN DimAccount  da ON ft.AccountID  = da.AccountID
JOIN DimCustomer dc ON da.CustomerID = dc.CustomerID
LIMIT 20;


--- RANK — Rank Customers by Total Transaction Value ---

SELECT
    dc.CustomerID,
    dc.FullName,
    dc.Region,
    SUM(ABS(ft.TransactionAmount))  AS Total_Value,
    RANK() OVER (
        ORDER BY SUM(ABS(ft.TransactionAmount)) DESC
    ) AS Customer_Rank
FROM FactTransaction ft
JOIN DimAccount  da ON ft.AccountID  = da.AccountID
JOIN DimCustomer dc ON da.CustomerID = dc.CustomerID
WHERE ft.Status = 'Success'
GROUP BY dc.CustomerID, dc.FullName, dc.Region
ORDER BY Customer_Rank;


---- DENSE_RANK — Top 3 Transactions Per Customer ----

SELECT * FROM (
    SELECT
        dc.FullName,
        ft.TransactionDate,
        ft.TransactionAmount,
        ft.TransactionChannel,
        DENSE_RANK() OVER (
            PARTITION BY dc.CustomerID
            ORDER BY ABS(ft.TransactionAmount) DESC
        ) AS txn_rank
    FROM FactTransaction ft
    JOIN DimAccount  da ON ft.AccountID  = da.AccountID
    JOIN DimCustomer dc ON da.CustomerID = dc.CustomerID
) ranked
WHERE txn_rank <= 3
LIMIT 20;


---- NTILE — Divide Customers into 4 Groups ---

SELECT
    dc.CustomerID,
    dc.FullName,
    dc.Region,
    SUM(ABS(ft.TransactionAmount)) AS Total_Value,
    NTILE(4) OVER (
        ORDER BY SUM(ABS(ft.TransactionAmount)) DESC
    ) AS Customer_Quartile
FROM FactTransaction ft
JOIN DimAccount  da ON ft.AccountID  = da.AccountID
JOIN DimCustomer dc ON da.CustomerID = dc.CustomerID
WHERE ft.Status = 'Success'
GROUP BY dc.CustomerID, dc.FullName, dc.Region
ORDER BY Total_Value DESC;


---- SUM OVER — Running Total Per Customer ----
SELECT
    dc.FullName,
    ft.TransactionDate,
    ABS(ft.TransactionAmount)      AS Txn_Amount,
    SUM(ABS(ft.TransactionAmount)) OVER (
        PARTITION BY dc.CustomerID
        ORDER BY ft.TransactionDate
        ROWS UNBOUNDED PRECEDING
    ) AS Running_Total
FROM FactTransaction ft
JOIN DimAccount  da ON ft.AccountID  = da.AccountID
JOIN DimCustomer dc ON da.CustomerID = dc.CustomerID
WHERE ft.Status = 'Success'
LIMIT 20;

 ---- LAG — Month over Month Growth ----
 
 WITH Monthly AS (
    SELECT
        DATE_FORMAT(TransactionDate, '%Y-%m') AS YearMonth,
        SUM(ABS(TransactionAmount))            AS Monthly_Volume
    FROM FactTransaction
    WHERE Status = 'Success'
    GROUP BY DATE_FORMAT(TransactionDate, '%Y-%m')
)
SELECT
    YearMonth,
    Monthly_Volume,
    LAG(Monthly_Volume) OVER (ORDER BY YearMonth) AS Prev_Month_Volume,
    ROUND(
        (Monthly_Volume - LAG(Monthly_Volume) OVER (ORDER BY YearMonth))
        * 100.0 / LAG(Monthly_Volume) OVER (ORDER BY YearMonth),
    2) AS MoM_Growth_Pct
FROM Monthly
ORDER BY YearMonth;


---- Moving 3 Month Average ----

WITH Monthly AS (
    SELECT
        DATE_FORMAT(TransactionDate, '%Y-%m') AS YearMonth,
        SUM(ABS(TransactionAmount))            AS Monthly_Volume
    FROM FactTransaction
    WHERE Status = 'Success'
    GROUP BY DATE_FORMAT(TransactionDate, '%Y-%m')
)
SELECT
    YearMonth,
    Monthly_Volume,
    ROUND(AVG(Monthly_Volume) OVER (
        ORDER BY YearMonth
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS Moving_3M_Avg
FROM Monthly
ORDER BY YearMonth;