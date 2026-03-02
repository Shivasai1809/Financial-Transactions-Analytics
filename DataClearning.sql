USE FinancialTransactionsDB;

--- Check NULL Values in FactTransaction----
SELECT
    SUM(CASE WHEN TransactionAmount IS NULL THEN 1 ELSE 0 END) AS Null_Amount,
    SUM(CASE WHEN AccountID IS NULL THEN 1 ELSE 0 END)         AS Null_AccountID,
    SUM(CASE WHEN TransactionDate IS NULL THEN 1 ELSE 0 END)   AS Null_Date,
    SUM(CASE WHEN Status IS NULL THEN 1 ELSE 0 END)            AS Null_Status
FROM FactTransaction;



---- Check NULL Values in DimCustomer ----
SELECT
    SUM(CASE WHEN FullName IS NULL THEN 1 ELSE 0 END)  AS Null_Name,
    SUM(CASE WHEN Email IS NULL THEN 1 ELSE 0 END)     AS Null_Email,
    SUM(CASE WHEN Region IS NULL THEN 1 ELSE 0 END)    AS Null_Region,
    SUM(CASE WHEN DOB IS NULL THEN 1 ELSE 0 END)       AS Null_DOB
FROM DimCustomer;


--- Check Duplicate Transactions ---
SELECT
    AccountID,
    TransactionDate,
    TransactionAmount,
    TransactionType,
    COUNT(*) AS Duplicate_Count
FROM FactTransaction
GROUP BY
    AccountID,
    TransactionDate,
    TransactionAmount,
    TransactionType
HAVING COUNT(*) > 1;


---- Check Negative Balance Accounts ----
SELECT
    AccountID,
    CustomerID,
    AccountType,
    Balance
FROM DimAccount
WHERE Balance < 0
ORDER BY Balance ASC;


--- Check Invalid Transaction Amounts ---
SELECT
    COUNT(*) AS Zero_Amount_Transactions
FROM FactTransaction
WHERE TransactionAmount = 0;


--- Check Transaction Status Values ---
SELECT
    Status,
    COUNT(*) AS Count
FROM FactTransaction
GROUP BY Status;


---- Check Customer Status Values ---
SELECT
    Status,
    COUNT(*) AS Count
FROM DimCustomer
GROUP BY Status;


--- Check Orphan Transactions ---
SELECT
    f.TransactionID,
    f.AccountID
FROM FactTransaction f
LEFT JOIN DimAccount a ON f.AccountID = a.AccountID
WHERE a.AccountID IS NULL;