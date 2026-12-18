-- Show table schema 
\d+ retail;

-- Show first 10 rows
SELECT * FROM retail limit 10;

-- Check # of records
SELECT COUNT(*) FROM retail;

-- number of clients (e.g. unique client ID)
SELECT COUNT(DISTINCT customer_id) FROM retail;

-- number of SKU/merchants (e.g. unique stock code)
SELECT MAX(invoice_date), MIN(invoice_date) FROM

-- Q5: number of SKU/merchants (e.g. unique stock code)
SELECT COUNT(DISTINCT stock_code) FROM retail;

-- Q6: Calculate average invoice amount excluding invoices with a negative amount (e.g. canceled orders have negative amount)
WITH totals AS (
    SELECT
        invoice_no,
        SUM(unit_price * quantity) AS total
    FROM retail
    GROUP BY invoice_no
    HAVING SUM(unit_price * quantity) > 0
)
SELECT avg(total) from totals;

-- Q7: Calculate total revenue (e.g. sum of unit_price * quantity)
SELECT SUM(unit_price * quantity) FROM retail;

-- Q8: Calculate total revenue by YYYYMM
SELECT
    TO_CHAR(invoice_date, 'YYYYMM')::INTEGER AS yyyymm,
    SUM(quantity * unit_price) AS revenue
FROM retail
GROUP BY yyyymm
ORDER BY yyyymm;