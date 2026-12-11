use retail_intelligence;
LOAD DATA LOCAL INFILE '/Users/ypragnesh/Desktop/retail-revenue-customer-intelligence/data/online_retail_cleaned.csv'
INTO TABLE retail_transactions
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    Invoice,
    StockCode,
    Description,
    Quantity,
    @InvoiceDate,
    Price,
    @Customer_ID,
    Country,
    Revenue,
    Is_Cancelled,
    Is_Bad_Debt,
    Transaction_Type
)
SET
    InvoiceDate = STR_TO_DATE(@InvoiceDate, '%Y-%m-%d %H:%i:%s'),
    Customer_ID = NULLIF(@Customer_ID, '');

SELECT COUNT(*) AS total_rows
FROM retail_transactions;
    
