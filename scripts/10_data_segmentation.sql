use datawarehouse;

/*
===============================================================================
Data Segmentation Analysis
===============================================================================
Purpose:
    - To group data into meaningful categories for targeted insights.
    - For customer segmentation, product categorization, or regional analysis.

SQL Functions Used:
    - CASE: Defines custom segmentation logic.
    - GROUP BY: Groups data into segments.
===============================================================================
*/

/*Segment products into cost ranges and 
count how many products fall into each segment*/
with product_cost_range as (
select
product_key,
product_name,
cost,
case when cost < 100 then 'Below 100'
	 when cost between 100 and 500 then '100 - 500'
     when cost between 501 and 1000 then '501 - 1000'
     else 'above 1000'
end as cost_range
from gold_dim_products
)
select
cost_range,
count(product_key) as total_products
from product_cost_range
group by cost_range
order by total_products desc
;


/*Group customers into three segments based on their spending behavior:
	- VIP: Customers with at least 12 months of history and spending more than €5,000.
	- Regular: Customers with at least 12 months of history but spending €5,000 or less.
	- New: Customers with a lifespan less than 12 months.
And find the total number of customers by each group
*/

with customer_spending as (
select
c.customer_key,
c.first_name,
c.last_name,
sum(s.sales_value) as total_spending,
-- max(order_date) as last_order,
-- min(order_date) as first_order,
timestampdiff(month, min(order_date), max(order_date)) as life_span
from gold_fact_sales s
left join gold_dim_customers c
on s.customer_key = c.customer_key
group by c.customer_key, c.first_name, c.last_name
)

select
customer_status,
count(customer_key) as total_customer
from (
select
customer_key,
first_name,
last_name,
total_spending,
life_span,
case when life_span < 12 then 'New'
	 when life_span >= 12 and total_spending <= 5000 then 'Regular'
     else 'VIP'
end as customer_status
from customer_spending
) as custmer_segment
group by customer_status
order by total_customer desc
;
