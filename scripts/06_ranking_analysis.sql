use datawarehouse;

/*
===============================================================================
Ranking Analysis
===============================================================================
Purpose:
    - To rank items (e.g., products, customers) based on performance or other metrics.
    - To identify top performers or laggards.

SQL Functions Used:
    - Window Ranking Functions: RANK(), DENSE_RANK(), ROW_NUMBER(), LIMIT
    - Clauses: GROUP BY, ORDER BY
===============================================================================
*/

-- Which 5 products Generating the Highest Revenue?
-- Simple Ranking
select
p.product_name,
sum(s.sales_value) as Total_revenue
from gold_fact_sales s
left join gold_dim_products p
on s.product_key = p.product_key
group by p.product_name
order by Total_revenue desc
limit 5
;

-- Complex but Flexibly Ranking Using Window Functions
select
product_name,
Total_revenue
from
(
select
p.product_name,
sum(s.sales_value) as Total_revenue,
dense_rank() over(order by sum(s.sales_value) desc) as rank_product
from gold_fact_sales s
left join gold_dim_products p
on s.product_key = p.product_key
group by p.product_name
) as ranked_products
where rank_product <= 5;

-- What are the 5 worst-performing products in terms of sales?
select
product_name,
Total_revenue
from
(
select
p.product_name,
sum(s.sales_value) as Total_revenue,
dense_rank() over(order by sum(s.sales_value) asc) as rank_product
from gold_fact_sales s
left join gold_dim_products p
on s.product_key = p.product_key
group by p.product_name
) as ranked_products
where rank_product <= 5;

-- Find the top 10 customers who have generated the highest revenue
select
first_name,
last_name,
Total_revenue
from
(
select
c.first_name,
c.last_name,
sum(s.sales_value) as Total_revenue,
dense_rank() over(order by sum(s.sales_value) desc) as rank_customers
from gold_fact_sales s
left join gold_dim_customers c
on s.customer_key = c.customer_key
group by c.first_name, c.last_name
) as ranked_customers
where rank_customers <= 10;

-- The 3 customers with the fewest orders placed
select
first_name,
last_name,
total_order
from
(
select
c.first_name,
c.last_name,
count(distinct order_number) as total_order,
ROW_NUMBER() over(order by count(distinct order_number) asc) as rank_customers
from gold_fact_sales s
left join gold_dim_customers c
on s.customer_key = c.customer_key
group by c.first_name, c.last_name
) as ranked_customers
where rank_customers <= 3;
