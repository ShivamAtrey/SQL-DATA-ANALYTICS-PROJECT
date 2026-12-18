use datawarehouse;

/*
===============================================================================
Measures Exploration (Key Metrics)
===============================================================================
Purpose:
    - To calculate aggregated metrics (e.g., totals, averages) for quick insights.
    - To identify overall trends or spot anomalies.

SQL Functions Used:
    - COUNT(), SUM(), AVG()
===============================================================================
*/

-- Find the Total Sales
select sum(sales_value) as total_sales from gold_fact_sales;

-- Find how many items are sold
select sum(quantity) as total_quantity from gold_fact_sales;

-- Find the average selling price
select avg(price) as average_price from gold_fact_sales;

-- Find the Total number of Orders
select count(order_number) as total_order from gold_fact_sales;
select count(distinct order_number) as total_order from gold_fact_sales;

-- Find the total number of products
select count(product_name) as total_product from gold_dim_products;
select count(distinct product_name) as total_product from gold_dim_products;

-- Find the total number of customers
select count(customer_key) as total_product from gold_dim_customers;

-- Find the total number of customers that has placed an order
select count(distinct customer_key) as total_product from gold_fact_sales;

-- Generate a Report that shows all key metrics of the business

SELECT 'Total Sales' AS Business_KPI, SUM(sales_value) AS KPI_Value FROM gold_fact_sales
UNION ALL
SELECT 'Total Quantity', SUM(quantity) FROM gold_fact_sales
UNION ALL
SELECT 'Average Price', round(AVG(price), 0) FROM gold_fact_sales
UNION ALL
SELECT 'Total Orders', COUNT(DISTINCT order_number) FROM gold_fact_sales
UNION ALL
SELECT 'Total Products', COUNT(DISTINCT product_name) FROM gold_dim_products
UNION ALL
SELECT 'Total Customers', COUNT(customer_key) FROM gold_dim_customers;