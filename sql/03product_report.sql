WITH basic_info AS (
SELECT
    s.order_number,
    s.order_date,
    s.customer_key,
    s.sales_amount,
    s.quantity,
    p.product_key,
    p.product_name,
    p.category,
    p.subcategory,
    p.cost
FROM sales s
LEFT JOIN
products p
ON s.product_key=p.product_key)

SELECT
product_key,
product_name,
category,
subcategory,
cost,
COUNT(DISTINCT(customer_key)) AS total_unique_customer,
COUNT(DISTINCT(order_number)) AS total_order,
SUM(sales_amount) AS total_sales,
SUM(cost*quantity) AS total_cost,
SUM(quantity) AS total_qty_sold,
MAX(order_date) AS last_order_date,
CASE
    WHEN SUM(sales_amount) > 50000 THEN 'High-Performer'
    WHEN SUM(sales_amount) >= 10000 THEN 'Mid-Range'
    ELSE 'Low-Performer'
END AS product_segment,

SUM(sales_amount) - SUM(cost * quantity) AS total_profit,
ROUND((SUM(sales_amount) - SUM(cost * quantity)) * 100
      / NULLIF(SUM(sales_amount), 0), 2) AS profit_margin_pct,
      
TIMESTAMPDIFF(month, MIN(order_date), MAX(order_date)) AS lifespan,
TIMESTAMPDIFF(MONTH, MAX(order_date), CURDATE()) AS recency,
CASE 
WHEN SUM(sales_amount) =0 THEN 0
ELSE ROUND(SUM(sales_amount)/COUNT(DISTINCT(order_number)),2) END avg_order_revanue,
												
CASE
    WHEN TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)) = 0
        THEN SUM(sales_amount)
    ELSE ROUND(SUM(sales_amount) /
         TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)), 2)
END AS avg_monthly_revenue                                           

FROM
basic_info
WHERE order_date IS NOT NULL
GROUP BY 1,2,3,4,5
