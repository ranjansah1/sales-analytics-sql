CREATE database sales_analytics;

-- YEAR-OVER-YEAR SALES COMPARISON: CURREEEENT YEAR VS PREVIOUS YEAR

WITH yearly_sales AS (
SELECT 
YEAR(order_date) AS order_year,
ROUND(COALESCE(SUM(sales_amount),2)) AS current_sales
FROM
sales
WHERE order_date IS NOT NULL
GROUP BY 1)

SELECT *,
LAG(current_sales) OVER(ORDER BY order_year) AS prv_year_sales
FROM
yearly_sales;

-- YEARLY SALES SUMMARY: TOTAL SALES, TOTAL ORDERS, AND TOTAL QUANTITY

SELECT 
YEAR( order_date) AS order_year,
SUM(sales_amount) AS total_sales,
COUNT(DISTINCT(order_number)) AS total_order,
SUM(quantity) AS total_qty
FROM sales
WHERE order_date IS NOT NULL
GROUP BY
1
ORDER BY 1;

-- CUMULATIVE ANALYSIS

-- MONTH-OVER-MONTH RUNNING TOTAL SALES
SELECT 
order_month,
total_sales,
SUM(total_sales) OVER(ORDER BY order_month) as running_total
FROM(
SELECT 
DATE_FORMAT(order_date, '%Y-%m-01') AS order_month,
ROUND(COALESCE(SUM(sales_amount)),2) AS total_sales
FROM sales
WHERE order_date IS NOT NULL
GROUP BY 1 )t;

-- PERFOMANCE ANALYSIS
-- =============================================================
-- Yearly Product Performance Analysis
-- Compares each product's yearly sales with:
--   1. its average yearly sales
--   2. its previous year's sales (Year-over-Year)
-- =============================================================

WITH yearly_product_sales AS (
SELECT 
YEAR(order_date) AS order_year,
product_name,
ROUND(COALESCE(SUM(sales_amount)),2) AS current_sales
FROM
sales s
LEFT JOIN
products p 
on s.product_key=p.product_key
WHERE order_date IS NOT NULL
GROUP BY 1,2 )

SELECT 
order_year,
product_name,
current_sales,
AVG(current_sales) OVER(partition by product_name) as Aavg_sales,
current_sales-AVG(current_sales) OVER(partition by product_name) AS sales_diff,
CASE
WHEN current_sales-AVG(current_sales) OVER(partition by product_name) >0 THEN 'Avg the above'
WHEN current_sales-AVG(current_sales) OVER(partition by product_name) <0 THEN 'Below the Avg'
ELSE 'Avg' END avg_change,
LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) AS prv_year_sales,
CASE
WHEN LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) IS NULL THEN 'No Previous Year'
WHEN current_sales > LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) THEN 'Increase'
WHEN current_sales < LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) THEN 'Decrease'
ELSE 'No Change' END AS prv_year_change
FROM
yearly_product_sales
GROUP BY
1,2
ORDER BY
3 DESC;

-- =============================================================
-- Part-to-Whole Analysis: Sales Contribution by Category
-- Shows each category's total sales and its percentage
-- share of overall sales.
-- =============================================================

WITH catg_sales AS(
SELECT 
category,
SUM(sales_amount) AS total_sales
FROM
products p
LEFT JOIN 
sales s
ON p.product_key = s.product_key
WHERE category IS NOT NULL
GROUP BY 1)

SELECT
category,
total_sales,
CONCAT(ROUND((total_sales/SUM(total_sales) OVER())*100,2),'%')AS precentage_total
FROM
catg_sales
WHERE total_sales IS NOT NULL
GROUP BY
1
ORDER BY
3 DESC;

-- =============================================================
-- Data Segmentation: Products by Cost Range
-- Groups products into cost ranges and counts
-- the number of products in each range.
-- =============================================================
SELECT 
cost_range,
COUNT(product_key) AS product_count
FROM(
SELECT 
product_key,
product_name,
CASE
WHEN cost <100 THEN 'Below-100'
WHEN cost BETWEEN 100 AND 500 THEN '100-500'
WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
ELSE 'Above-1000' END cost_range
FROM
products
WHERE cost is not null)AS t
GROUP BY cost_range
ORDER BY product_count DESC;


-- =============================================================
-- Customer Segmentation: VIP, Regular and New
-- Segments customers by lifespan and total spending:
--   VIP     : 12+ months and spending above 5000
--   Regular : 12+ months and spending 5000 or less
--   New     : lifespan under 12 months
-- Shows the total number of customers in each segment.
-- =============================================================

WITH cust_spending AS (
SELECT 
c.customer_key as customers,
SUM(sales_amount) AS  total_spending,
MIN(order_date) AS first_order_date,
MAX(order_date) AS last_order_date,
timestampdiff(MONTH,MIN(order_date),MAX(order_date) ) as lifespan
FROM
sales s
RIGHT JOIN
customers c
ON s.customer_key=c.customer_key 
GROUP BY
1)
SELECT 
customer_segment,
COUNT(customers) as cust_segment_distribution
FROM(
SELECT
customers,
total_spending,
lifespan,
CASE
WHEN lifespan >=12 AND total_spending > 5000 THEN 'VIP'
WHEN lifespan >=12 AND total_spending <= 5000 THEN 'Regular'
ELSE 'New' END customer_segment
FROM
cust_spending) AS c
GROUP BY
customer_segment
ORDER BY
2 DESC



