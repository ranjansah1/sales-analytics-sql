CREATE OR REPLACE VIEW customer_report AS
WITH basic_info AS (
SELECT
s.order_number,
s.product_key,
s.order_date,
s.sales_amount,
s.quantity,
c.customer_key,
CONCAT(c.first_name, ' ',last_name) AS cus_name,
TIMESTAMPDIFF(YEAR, c.birthdate, CURDATE()) AS age
FROM sales s
LEFT JOIN
customers c
ON s.customer_key=c.customer_key
WHERE s.order_date IS NOT NULL),

custumer_segment AS(
SELECT
customer_key,
cus_name,
age,
SUM(sales_amount) AS total_spending,
COUNT(DISTINCT(order_number)) AS total_orders,
SUM(quantity) AS total_qty,
COUNT(DISTINCT(product_key)) AS total_product,
MIN(order_date) AS fist_order,
MAX(order_date) last_order_date,
TIMESTAMPDIFF(month, MIN(order_date), MAX(order_date)) AS lifespan
FROM
basic_info
GROUP BY 1,2,3)
       -- FINAL REPORT: SEGMENTATION & KPI
SELECT 
customer_key,
cus_name,
age,
CASE    -- ---- Age Group Segmentation -----------------
WHEN age<20 THEN 'Under-20'
WHEN age BETWEEN 20 AND 29 THEN '20-29'
WHEN age BETWEEN 30 AND 39 THEN '30-39'
WHEN age BETWEEN 40 AND 49 THEN '40-49'
ELSE '50 and Above' END age_group,
	-- Customer Catogary Segmentation (VIP , Regular & New) ------------
CASE
WHEN lifespan >=12 AND total_spending >5000 THEN 'VIP'
WHEN lifespan >=12 AND total_spending <= 5000 THEN 'Regular'
ELSE 'NEW' END customer_segment,
-- Recency (MOnth Since Last order) ----------
last_order_date,
TIMESTAMPDIFF(MONTH, last_order_date, CURDATE()) AS recency,
lifespan,
total_spending,
total_orders,
total_qty,
total_product,
CASE   -- Average Order Value (AOV)
WHEN total_orders=0 THEN 0
ELSE ROUND(total_spending / total_orders,2) END AOV,
CASE
WHEN lifespan =0 THEN 0        -- Average Monthly Spend
ELSE ROUND(total_spending/lifespan,2) END avg_monthly_spend
FROM custumer_segment