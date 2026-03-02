USE FinancialTransactionsDB;

SELECT 'DimProductCategory' AS TableName, COUNT(*) AS 'Rows' FROM DimProductCategory
UNION ALL
SELECT 'DimProductSubCategory', COUNT(*) AS 'Rows' FROM DimProductSubCategory
UNION ALL
SELECT 'DimProduct', COUNT(*) AS 'Rows' FROM DimProduct
UNION ALL
SELECT 'DimCustomer', COUNT(*) AS 'Rows' FROM DimCustomer
UNION ALL
SELECT 'DimAccount', COUNT(*) AS 'Rows' FROM DimAccount
UNION ALL
SELECT 'FactTransaction', COUNT(*) AS 'Rows' FROM FactTransaction;