use retail_intelligence;

select * from retail_transactions limit 10;

SELECT COUNT(DISTINCT Invoice) AS unique_invoices
FROM retail_transactions;

SELECT
    Country,
    COUNT(*) AS transaction_records
FROM retail_transactions
GROUP BY Country
ORDER BY transaction_records DESC;

SELECT
    COUNT(*) AS total_records,
    SUM(Revenue) AS total_revenue,
    AVG(Revenue) AS average_revenue
FROM retail_transactions
WHERE Transaction_Type = 'Regular Transaction';


SELECT COUNT(*) AS cancellation_records
FROM retail_transactions
WHERE Transaction_Type = 'Cancellation';

SELECT
    Country,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM retail_transactions
WHERE Transaction_Type = 'Regular Transaction'
GROUP BY Country
ORDER BY total_revenue DESC
LIMIT 10;

SELECT
    COUNT(*) AS total_records,
    SUM(Revenue) AS total_revenue,
    AVG(Revenue) AS average_revenue,
    MIN(Revenue) AS minimum_revenue,
    MAX(Revenue) AS maximum_revenue
FROM retail_transactions
WHERE Transaction_Type = 'Regular Transactions';

SELECT
    Transaction_Type,
    COUNT(*) AS total_records
FROM retail_transactions
GROUP BY Transaction_Type;

SELECT *
FROM retail_transactions
LIMIT 5;

TRUNCATE TABLE retail_transactions;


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
    Is_Cancelled,
    Is_Bad_Debt,
    Revenue,
    Transaction_Type
)
SET
    InvoiceDate = STR_TO_DATE(@InvoiceDate, '%Y-%m-%d %H:%i:%s'),
    Customer_ID = NULLIF(@Customer_ID, '');

SELECT
    Invoice,
    Quantity,
    Price,
    Revenue,
    Is_Cancelled,
    Is_Bad_Debt
FROM retail_transactions
LIMIT 5;

SELECT COUNT(*) FROM retail_transactions;

SELECT
    COUNT(*) AS total_records,
    SUM(Revenue) AS total_revenue,
    AVG(Revenue) AS average_revenue,
    MIN(Revenue) AS minimum_revenue,
    MAX(Revenue) AS maximum_revenue
FROM retail_transactions
WHERE Transaction_Type = 'Regular Transaction';

SELECT
    Country,
    COUNT(*) AS total_records,
    ROUND(SUM(Revenue), 2) AS total_revenue,
    ROUND(AVG(Revenue), 2) AS average_revenue
FROM retail_transactions
WHERE Transaction_Type = 'Regular Transaction'
GROUP BY Country
ORDER BY total_revenue DESC
LIMIT 10;


SELECT
    YEAR(InvoiceDate) AS sales_year,
    MONTH(InvoiceDate) AS sales_month,
    COUNT(*) AS transaction_records,
    ROUND(SUM(Revenue), 2) AS monthly_revenue
FROM retail_transactions
WHERE Transaction_Type = 'Regular Transaction'
GROUP BY
    YEAR(InvoiceDate),
    MONTH(InvoiceDate)
ORDER BY
    sales_year,
    sales_month;
    
SELECT
    StockCode,
    Description,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM retail_transactions
WHERE Transaction_Type = 'Regular Transaction'
GROUP BY
    StockCode,
    Description
ORDER BY total_revenue DESC
LIMIT 10;

SELECT
    Customer_ID,
    COUNT(DISTINCT Invoice) AS total_orders,
    ROUND(SUM(Revenue), 2) AS total_spent
FROM retail_transactions
WHERE Transaction_Type = 'Regular Transaction'
AND Customer_ID IS NOT NULL
GROUP BY Customer_ID
ORDER BY total_spent DESC
LIMIT 10;

SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN order_count = 1 THEN 1 ELSE 0 END)
        AS one_time_customers,
    SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END)
        AS repeat_customers
FROM (
    SELECT
        Customer_ID,
        COUNT(DISTINCT Invoice) AS order_count
    FROM retail_transactions
    WHERE Transaction_Type = 'Regular Transaction'
      AND Customer_ID IS NOT NULL
    GROUP BY Customer_ID
) AS customer_orders;

SELECT
    Customer_ID,
    DATEDIFF(
        '2011-12-10',
        MAX(InvoiceDate)
    ) AS Recency,
    COUNT(DISTINCT Invoice) AS Frequency,
    ROUND(SUM(Revenue), 2) AS Monetary
FROM retail_transactions
WHERE Transaction_Type = 'Regular Transaction'
  AND Customer_ID IS NOT NULL
GROUP BY Customer_ID
ORDER BY Monetary DESC
LIMIT 10;



WITH RFM AS (
    SELECT
        Customer_ID,
        DATEDIFF(
            '2011-12-10',
            MAX(InvoiceDate)
        ) AS Recency,
        COUNT(DISTINCT Invoice) AS Frequency,
        ROUND(SUM(Revenue), 2) AS Monetary
    FROM retail_transactions
    WHERE Transaction_Type = 'Regular Transaction'
      AND Customer_ID IS NOT NULL
    GROUP BY Customer_ID
),

RFM_Scores AS (
    SELECT
        Customer_ID,
        Recency,
        Frequency,
        Monetary,

        NTILE(5) OVER (
            ORDER BY Recency DESC
        ) AS R_Score,

        NTILE(5) OVER (
            ORDER BY Frequency ASC
        ) AS F_Score,

        NTILE(5) OVER (
            ORDER BY Monetary ASC
        ) AS M_Score

    FROM RFM
)

SELECT
    *,
    CONCAT(R_Score, F_Score, M_Score) AS RFM_Segment
FROM RFM_Scores
ORDER BY Monetary DESC
LIMIT 20;


SELECT
    StockCode,
    Description,
    COUNT(DISTINCT Invoice) AS total_orders,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Revenue), 2) AS total_spent
FROM retail_transactions
WHERE Customer_ID = '12346.0'
  AND Transaction_Type = 'Regular Transaction'
GROUP BY StockCode, Description
ORDER BY total_spent DESC;


SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    Price,
    Revenue,
    InvoiceDate,
    Customer_ID,
    Transaction_Type
FROM retail_transactions
WHERE Customer_ID = '12346.0'
  AND StockCode = '23166'
ORDER BY InvoiceDate;


SELECT
    Invoice,
    InvoiceDate,
    StockCode,
    Description,
    Quantity,
    Price,
    Revenue,
    Transaction_Type
FROM retail_transactions
WHERE Customer_ID = '12346.0'
  AND StockCode = '23166'
ORDER BY InvoiceDate;


SELECT
    Customer_ID,
    ROUND(SUM(Revenue), 2) AS net_revenue,
    SUM(CASE
        WHEN Is_Cancelled = 1 THEN 1
        ELSE 0
    END) AS cancellation_records,
    COUNT(*) AS total_records
FROM retail_transactions
WHERE Customer_ID = '12346.0'
GROUP BY Customer_ID;


SELECT
    Invoice,
    InvoiceDate,
    StockCode,
    Description,
    Quantity,
    Price,
    Revenue,
    Transaction_Type
FROM retail_transactions
WHERE Customer_ID = '12346.0'
ORDER BY InvoiceDate;


SELECT
    Invoice,
    InvoiceDate,
    StockCode,
    Description,
    Quantity,
    Price,
    Revenue,
    Transaction_Type
FROM retail_transactions
WHERE Customer_ID = '12346.0'
  AND Invoice IN ('C495800', 'C514024');


SELECT
    Invoice,
    InvoiceDate,
    Description,
    Quantity,
    Price,
    Revenue,
    Customer_ID,
    Transaction_Type
FROM retail_transactions
WHERE Customer_ID = '12346.0'
  AND Invoice IN ('C495800', 'C514024');
  
  SELECT
    Transaction_Type,
    COUNT(*) AS total_records,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM retail_transactions
WHERE Customer_ID = '12346.0'
GROUP BY Transaction_Type
ORDER BY total_revenue;


SELECT
    StockCode,
    Description,
    Transaction_Type,
    COUNT(*) AS total_records,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM retail_transactions
WHERE Customer_ID = '12346.0'
GROUP BY
    StockCode,
    Description,
    Transaction_Type
ORDER BY StockCode, Transaction_Type;

SELECT
    StockCode,
    Description,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Revenue), 2) AS total_spending
FROM retail_transactions
WHERE Customer_ID = '12346.0'
  AND Transaction_Type = 'Regular Transaction'
  AND StockCode NOT IN ('23166', 'TEST001', 'TEST002')
GROUP BY StockCode, Description
ORDER BY total_spending DESC;

SELECT
    StockCode,
    Description,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Revenue), 2) AS total_spending
FROM retail_transactions
WHERE Customer_ID = '12346.0'
  AND Transaction_Type = 'Regular Transaction'
  AND StockCode NOT IN ('23166', 'TEST001', 'TEST002')
GROUP BY StockCode, Description
ORDER BY total_spending DESC;


SELECT
    sales.Customer_ID,
    sales.Invoice AS Original_Invoice,
    cancellations.Invoice AS Cancellation_Invoice,
    sales.StockCode,
    sales.Description,
    sales.Quantity AS Original_Quantity,
    cancellations.Quantity AS Cancelled_Quantity,
    sales.Price,
    sales.InvoiceDate AS Purchase_Date,
    cancellations.InvoiceDate AS Cancellation_Date,
    sales.Revenue AS Original_Revenue,
    cancellations.Revenue AS Cancellation_Revenue
FROM retail_transactions AS sales
JOIN retail_transactions AS cancellations
    ON sales.Customer_ID = cancellations.Customer_ID
    AND sales.StockCode = cancellations.StockCode
    AND sales.Quantity = -cancellations.Quantity
    AND sales.Price = cancellations.Price
    AND cancellations.Invoice LIKE 'C%'
    AND cancellations.InvoiceDate >= sales.InvoiceDate
WHERE sales.Customer_ID = '12346.0'
  AND sales.Transaction_Type = 'Regular Transaction'
ORDER BY sales.InvoiceDate;


SELECT
    sales.Customer_ID,
    COUNT(*) AS matched_pairs,
    ROUND(SUM(sales.Revenue), 2) AS original_revenue,
    ROUND(SUM(cancellations.Revenue), 2) AS cancellation_revenue,
    ROUND(
        SUM(sales.Revenue) + SUM(cancellations.Revenue),
        2
    ) AS net_revenue
FROM retail_transactions AS sales
JOIN retail_transactions AS cancellations
    ON sales.Customer_ID = cancellations.Customer_ID
    AND sales.StockCode = cancellations.StockCode
    AND sales.Quantity = -cancellations.Quantity
    AND sales.Price = cancellations.Price
    AND cancellations.Invoice LIKE 'C%'
    AND cancellations.InvoiceDate >= sales.InvoiceDate
WHERE sales.Customer_ID = '12346.0'
  AND sales.Transaction_Type = 'Regular Transaction'
GROUP BY sales.Customer_ID;


SELECT
    Transaction_Type,
    COUNT(*) AS total_records,
    COUNT(DISTINCT Customer_ID) AS affected_customers,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM retail_transactions
GROUP BY Transaction_Type
ORDER BY total_records DESC;

SELECT
    StockCode,
    Description,
    COUNT(*) AS total_records,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Revenue), 2) AS total_revenue,
    COUNT(DISTINCT Customer_ID) AS affected_customers
FROM retail_transactions
WHERE Transaction_Type = 'Negative Quantity Adjustment'
GROUP BY StockCode, Description
ORDER BY total_records DESC
LIMIT 20;

SELECT
    StockCode,
    Description,
    COUNT(*) AS total_records,
    COUNT(DISTINCT Customer_ID) AS affected_customers,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM retail_transactions
WHERE Transaction_Type = 'Cancellation'
GROUP BY StockCode, Description
ORDER BY total_revenue ASC
LIMIT 20;

SELECT
    StockCode,
    Description,
    Invoice,
    InvoiceDate,
    Customer_ID,
    Quantity,
    Price,
    Revenue
FROM retail_transactions
WHERE Transaction_Type = 'Cancellation'
  AND StockCode IN (
      'M',
      'AMAZONFEE',
      'BANK CHARGES',
      'D',
      'CRUK',
      'S'
  )
ORDER BY Revenue ASC
LIMIT 30;

SELECT
    Invoice,
    InvoiceDate,
    Customer_ID,
    Quantity,
    Price,
    Revenue,
    COUNT(*) AS line_count
FROM retail_transactions
WHERE StockCode = 'M'
GROUP BY
    Invoice,
    InvoiceDate,
    Customer_ID,
    Quantity,
    Price,
    Revenue
ORDER BY Revenue ASC
LIMIT 30;

SELECT
    Invoice,
    InvoiceDate,
    StockCode,
    Description,
    Quantity,
    Price,
    Revenue,
    Transaction_Type
FROM retail_transactions
WHERE Customer_ID = '15098.0'
ORDER BY InvoiceDate;

SELECT
    Invoice,
    InvoiceDate,
    StockCode,
    Description,
    Quantity,
    Price,
    Revenue,
    Transaction_Type
FROM retail_transactions
WHERE Customer_ID = '17399.0'
ORDER BY InvoiceDate;

SELECT
    Invoice,
    InvoiceDate,
    Customer_ID,
    StockCode,
    Description,
    Quantity,
    Price,
    Revenue,
    Transaction_Type
FROM retail_transactions
WHERE ABS(Revenue - 25111.09) < 0.01
   OR ABS(Revenue + 25111.09) < 0.01
ORDER BY InvoiceDate;

SELECT
    StockCode,
    Description,
    COUNT(*) AS cancellation_records,
    COUNT(DISTINCT Customer_ID) AS affected_customers,
    ROUND(SUM(Revenue), 2) AS cancellation_revenue
FROM retail_transactions
WHERE Transaction_Type = 'Cancellation'
  AND StockCode NOT IN (
      'M',
      'AMAZONFEE',
      'BANK CHARGES',
      'D',
      'POST',
      'CRUK',
      'S'
  )
GROUP BY StockCode, Description
ORDER BY cancellation_revenue ASC
LIMIT 20;


SELECT
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM retail_transactions AS sales
            WHERE sales.Customer_ID = cancellations.Customer_ID
              AND sales.StockCode = cancellations.StockCode
              AND sales.Price = cancellations.Price
              AND sales.Quantity = -cancellations.Quantity
              AND sales.InvoiceDate <= cancellations.InvoiceDate
              AND sales.Transaction_Type = 'Regular Transaction'
        )
        THEN 'Matched'
        ELSE 'Unmatched'
    END AS matching_status,

    COUNT(*) AS cancellation_records,

    ROUND(SUM(cancellations.Revenue), 2) AS cancellation_revenue

FROM retail_transactions AS cancellations

WHERE cancellations.Transaction_Type = 'Cancellation'
  AND cancellations.Customer_ID IS NOT NULL
  AND cancellations.StockCode NOT IN (
      'M', 'AMAZONFEE', 'BANK CHARGES',
      'D', 'POST', 'CRUK', 'S'
  )

GROUP BY matching_status;

SHOW INDEX FROM retail_transactions;

SHOW CREATE TABLE retail_transactions;

CREATE INDEX idx_customer_stock
ON retail_transactions (Customer_ID, StockCode);

CREATE INDEX idx_invoice_date
ON retail_transactions (InvoiceDate);

CREATE INDEX idx_transaction_type
ON retail_transactions (Transaction_Type);

SHOW INDEX FROM retail_transactions;

SELECT
    StockCode,
    Description,
    COUNT(*) AS cancellation_records,
    COUNT(DISTINCT Customer_ID) AS affected_customers,
    SUM(Quantity) AS total_cancelled_quantity,
    ROUND(SUM(Revenue), 2) AS cancellation_revenue
FROM retail_transactions
WHERE Transaction_Type = 'Cancellation'
  AND Customer_ID IS NOT NULL
  AND StockCode NOT IN (
      'M',
      'AMAZONFEE',
      'BANK CHARGES',
      'D',
      'POST',
      'CRUK',
      'S'
  )
GROUP BY StockCode, Description
ORDER BY cancellation_revenue ASC
LIMIT 15;

SELECT
    sales.Customer_ID,
    sales.Invoice AS Original_Invoice,
    cancellations.Invoice AS Cancellation_Invoice,
    sales.StockCode,
    sales.Quantity AS Original_Quantity,
    cancellations.Quantity AS Cancelled_Quantity,
    sales.Price,
    sales.InvoiceDate AS Purchase_Date,
    cancellations.InvoiceDate AS Cancellation_Date,
    DATEDIFF(
        cancellations.InvoiceDate,
        sales.InvoiceDate
    ) AS Days_To_Cancellation,
    sales.Revenue AS Original_Revenue,
    cancellations.Revenue AS Cancellation_Revenue,
    ROUND(
        sales.Revenue + cancellations.Revenue,
        2
    ) AS Net_Revenue
FROM retail_transactions AS sales
JOIN retail_transactions AS cancellations
    ON sales.Customer_ID = cancellations.Customer_ID
    AND sales.StockCode = cancellations.StockCode
    AND sales.Quantity = -cancellations.Quantity
    AND sales.Price = cancellations.Price
    AND cancellations.Invoice LIKE 'C%'
    AND cancellations.InvoiceDate >= sales.InvoiceDate
WHERE sales.Transaction_Type = 'Regular Transaction'
  AND cancellations.Transaction_Type = 'Cancellation'
  AND sales.StockCode = '23843';


SELECT
    COUNT(*) AS cancellation_records,
    COUNT(DISTINCT Customer_ID) AS affected_customers,
    ROUND(AVG(ABS(Revenue)), 2) AS average_cancellation_value,
    ROUND(SUM(ABS(Revenue)), 2) AS total_cancellation_value
FROM retail_transactions
WHERE Transaction_Type = 'Cancellation'
  AND StockCode = '22423'
  AND Customer_ID IS NOT NULL;

SELECT
    COUNT(*) AS matched_records,
    COUNT(DISTINCT cancellations.Customer_ID)
        AS matched_customers,
    ROUND(SUM(ABS(cancellations.Revenue)), 2)
        AS matched_cancellation_value
FROM retail_transactions AS cancellations
WHERE cancellations.Transaction_Type = 'Cancellation'
  AND cancellations.StockCode = '22423'
  AND cancellations.Customer_ID IS NOT NULL
  AND EXISTS (
      SELECT 1
      FROM retail_transactions AS sales
      WHERE sales.Customer_ID = cancellations.Customer_ID
        AND sales.StockCode = cancellations.StockCode
        AND sales.Quantity = -cancellations.Quantity
        AND sales.Price = cancellations.Price
        AND sales.InvoiceDate <= cancellations.InvoiceDate
        AND sales.Transaction_Type = 'Regular Transaction'
  );

SELECT
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM retail_transactions AS sales
            WHERE sales.Customer_ID = cancellations.Customer_ID
              AND sales.StockCode = cancellations.StockCode
              AND sales.Transaction_Type = 'Regular Transaction'
              AND sales.InvoiceDate <= cancellations.InvoiceDate
        )
        THEN 'Same customer and product found'
        ELSE 'No earlier regular sale found'
    END AS investigation_group,
    COUNT(*) AS cancellation_records,
    ROUND(SUM(ABS(cancellations.Revenue)), 2)
        AS cancellation_value
FROM retail_transactions AS cancellations
WHERE cancellations.Transaction_Type = 'Cancellation'
  AND cancellations.StockCode = '22423'
  AND cancellations.Customer_ID IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM retail_transactions AS sales
      WHERE sales.Customer_ID = cancellations.Customer_ID
        AND sales.StockCode = cancellations.StockCode
        AND sales.Quantity = -cancellations.Quantity
        AND sales.Price = cancellations.Price
        AND sales.InvoiceDate <= cancellations.InvoiceDate
        AND sales.Transaction_Type = 'Regular Transaction'
  )
GROUP BY investigation_group;


SELECT
    cancellations.Customer_ID,
    cancellations.Invoice AS Cancellation_Invoice,
    cancellations.InvoiceDate AS Cancellation_Date,
    cancellations.Quantity AS Cancelled_Quantity,
    cancellations.Price AS Cancellation_Price,
    sales.Invoice AS Original_Invoice,
    sales.InvoiceDate AS Purchase_Date,
    sales.Quantity AS Original_Quantity,
    sales.Price AS Original_Price,
    DATEDIFF(
        cancellations.InvoiceDate,
        sales.InvoiceDate
    ) AS Days_To_Cancellation
FROM retail_transactions AS cancellations
JOIN retail_transactions AS sales
    ON sales.Customer_ID = cancellations.Customer_ID
    AND sales.StockCode = cancellations.StockCode
    AND sales.Transaction_Type = 'Regular Transaction'
    AND sales.InvoiceDate <= cancellations.InvoiceDate
WHERE cancellations.Transaction_Type = 'Cancellation'
  AND cancellations.StockCode = '22423'
  AND cancellations.Customer_ID IS NOT NULL
  AND cancellations.Invoice IN (
      SELECT c.Invoice
      FROM retail_transactions AS c
      WHERE c.Transaction_Type = 'Cancellation'
        AND c.StockCode = '22423'
        AND c.Customer_ID IS NOT NULL
        AND NOT EXISTS (
            SELECT 1
            FROM retail_transactions AS s
            WHERE s.Customer_ID = c.Customer_ID
              AND s.StockCode = c.StockCode
              AND s.Quantity = -c.Quantity
              AND s.Price = c.Price
              AND s.InvoiceDate <= c.InvoiceDate
              AND s.Transaction_Type = 'Regular Transaction'
        )
  )
ORDER BY cancellations.InvoiceDate
LIMIT 20;



SELECT
    Customer_ID,
    Price,
    SUM(
        CASE
            WHEN Transaction_Type = 'Regular Transaction'
            THEN Quantity
            ELSE 0
        END
    ) AS purchased_quantity,
    SUM(
        CASE
            WHEN Transaction_Type = 'Cancellation'
            THEN ABS(Quantity)
            ELSE 0
        END
    ) AS cancelled_quantity,
    SUM(
        CASE
            WHEN Transaction_Type = 'Regular Transaction'
            THEN Quantity
            WHEN Transaction_Type = 'Cancellation'
            THEN Quantity
            ELSE 0
        END
    ) AS net_quantity
FROM retail_transactions
WHERE StockCode = '22423'
  AND Customer_ID IS NOT NULL
GROUP BY Customer_ID, Price
ORDER BY net_quantity ASC
LIMIT 20;


SELECT
    CASE
        WHEN net_quantity > 0 THEN 'Positive Net Quantity'
        WHEN net_quantity = 0 THEN 'Zero Net Quantity'
        ELSE 'Negative Net Quantity'
    END AS reconciliation_status,
    COUNT(*) AS customer_price_groups,
    SUM(ABS(net_quantity)) AS total_quantity_difference
FROM (
    SELECT
        Customer_ID,
        Price,
        SUM(
            CASE
                WHEN Transaction_Type = 'Regular Transaction'
                    THEN Quantity
                WHEN Transaction_Type = 'Cancellation'
                    THEN Quantity
                ELSE 0
            END
        ) AS net_quantity
    FROM retail_transactions
    WHERE StockCode = '22423'
      AND Customer_ID IS NOT NULL
    GROUP BY Customer_ID, Price
) AS reconciliation
GROUP BY reconciliation_status;



SELECT
    Customer_ID,
    Price,
    SUM(
        CASE
            WHEN Transaction_Type = 'Regular Transaction'
                THEN Quantity
            WHEN Transaction_Type = 'Cancellation'
                THEN Quantity
            ELSE 0
        END
    ) AS net_quantity,
    SUM(
        CASE
            WHEN Transaction_Type = 'Regular Transaction'
                THEN Quantity
            ELSE 0
        END
    ) AS purchased_quantity,
    SUM(
        CASE
            WHEN Transaction_Type = 'Cancellation'
                THEN ABS(Quantity)
            ELSE 0
        END
    ) AS cancelled_quantity
FROM retail_transactions
WHERE StockCode = '22423'
  AND Customer_ID IS NOT NULL
GROUP BY Customer_ID, Price
HAVING net_quantity < 0
ORDER BY net_quantity ASC;


SELECT
    cancellations.Customer_ID,
    cancellations.Price AS Cancellation_Price,
    sales.Price AS Purchase_Price,
    SUM(sales.Quantity) AS Purchased_Quantity,
    COUNT(DISTINCT sales.Invoice) AS Purchase_Invoices
FROM retail_transactions AS cancellations
LEFT JOIN retail_transactions AS sales
    ON sales.Customer_ID = cancellations.Customer_ID
    AND sales.StockCode = cancellations.StockCode
    AND sales.Transaction_Type = 'Regular Transaction'
    AND sales.InvoiceDate <= cancellations.InvoiceDate
WHERE cancellations.Transaction_Type = 'Cancellation'
  AND cancellations.StockCode = '22423'
  AND cancellations.Customer_ID IN (
      '16700.0',
      '15694.0',
      '13650.0',
      '13485.0',
      '17820.0',
      '17511.0',
      '13319.0',
      '17139.0'
  )
GROUP BY
    cancellations.Customer_ID,
    cancellations.Price,
    sales.Price
ORDER BY cancellations.Customer_ID, sales.Price;



SELECT
    Invoice,
    InvoiceDate,
    StockCode,
    Description,
    Quantity,
    Price,
    Revenue,
    Transaction_Type
FROM retail_transactions
WHERE Customer_ID = '16700.0'
  AND StockCode = '22423'
ORDER BY InvoiceDate;


SELECT
    sales.Customer_ID,
    sales.Invoice AS Original_Invoice,
    cancellations.Invoice AS Cancellation_Invoice,
    sales.StockCode,
    sales.Quantity AS Original_Quantity,
    cancellations.Quantity AS Cancelled_Quantity,
    sales.Price AS Original_Price,
    cancellations.Price AS Cancellation_Price,
    ROUND(
        (sales.Price - cancellations.Price)
        * ABS(cancellations.Quantity), 2
    ) AS Revenue_Difference,
    DATEDIFF(
        cancellations.InvoiceDate,
        sales.InvoiceDate
    ) AS Days_To_Cancellation
FROM retail_transactions AS sales
JOIN retail_transactions AS cancellations
    ON sales.Customer_ID = cancellations.Customer_ID
    AND sales.StockCode = cancellations.StockCode
    AND sales.Quantity = -cancellations.Quantity
    AND sales.Price <> cancellations.Price
    AND cancellations.InvoiceDate >= sales.InvoiceDate
WHERE sales.Transaction_Type = 'Regular Transaction'
  AND cancellations.Transaction_Type = 'Cancellation'
  AND sales.StockCode = '22423'
ORDER BY ABS(Revenue_Difference) DESC
LIMIT 20;


SELECT
    Invoice,
    InvoiceDate,
    Quantity,
    Price,
    Revenue,
    Transaction_Type
FROM retail_transactions
WHERE Customer_ID = '14911.0'
  AND StockCode = '22423'
ORDER BY InvoiceDate;

SELECT
    Invoice,
    StockCode,
    InvoiceDate,
    Quantity,
    Price,
    Revenue,
    COUNT(*) AS row_count
FROM retail_transactions
WHERE Customer_ID = '14911.0'
  AND StockCode = '22423'
GROUP BY
    Invoice,
    StockCode,
    InvoiceDate,
    Quantity,
    Price,
    Revenue
HAVING COUNT(*) > 1
ORDER BY InvoiceDate;

SELECT
    Invoice,
    InvoiceDate,
    Quantity,
    Price,
    Revenue
FROM retail_transactions
WHERE Customer_ID = '14911.0'
  AND StockCode = '22423'
  AND Transaction_Type = 'Regular Transaction'
  AND InvoiceDate <= '2010-11-05 13:58:00'
ORDER BY InvoiceDate DESC
LIMIT 10;


SELECT
    Invoice,
    StockCode,
    InvoiceDate,
    Quantity,
    Price,
    Revenue,
    COUNT(*) AS duplicate_count
FROM retail_transactions
GROUP BY
    Invoice,
    StockCode,
    InvoiceDate,
    Quantity,
    Price,
    Revenue
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC
LIMIT 20;

SELECT *
FROM retail_transactions
WHERE Invoice = '555524'
  AND StockCode IN ('22698', '22697')
ORDER BY StockCode;

SELECT
    Invoice,
    StockCode,
    COUNT(*) AS rows_per_product,
    SUM(Quantity) AS total_quantity,
    SUM(Revenue) AS total_revenue
FROM retail_transactions
WHERE Invoice = '555524'
GROUP BY Invoice, StockCode;

SELECT
    Invoice,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT StockCode) AS unique_products,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Revenue), 2) AS total_revenue
FROM retail_transactions
WHERE Invoice = '555524'
GROUP BY Invoice;
