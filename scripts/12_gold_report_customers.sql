use datawarehouse;

/*
===============================================================================
Customer Report
===============================================================================
Purpose:
    - This report consolidates key customer metrics and behaviors

Highlights:
    1. Gathers essential fields such as names, ages, and transaction details.
	2. Segments customers into categories (VIP, Regular, New) and age groups.
    3. Aggregates customer-level metrics:
	   - total orders
	   - total sales
	   - total quantity purchased
	   - total products
	   - lifespan (in months)
    4. Calculates valuable KPIs:
	    - recency (months since last order)
		- average order value
		- average monthly spend
===============================================================================
*/

-- =============================================================================
-- Create Report: gold_report_customers
-- =============================================================================

drop view if exists gold_report_customers;

create view gold_report_customers as
with base_query as (
select
c.customer_key,
c.customer_number,
concat(c.first_name, ' ', c.last_name) as customer_name,
timestampdiff(year, c.birthdate, now()) as age,
s.product_key,
s.order_number,
s.order_date,
s.sales_value,
s.quantity,
s.price
from gold_fact_sales as s
left join gold_dim_customers as c
on s.customer_key = c.customer_key
where order_date is not null
), customer_aggregation as (
select
customer_key,
customer_number,
customer_name,
age,
max(order_date) as last_order_date,
count(distinct order_number) as total_order,
sum(sales_value) as total_sales,
sum(quantity) as total_quantity_purchased,
count(distinct product_key) as total_products,
timestampdiff(month, min(order_date), max(order_date)) as life_span
from base_query
group by customer_key,
customer_number,
customer_name,
age
)
select
customer_key,
customer_number,
customer_name,
age,
case when age < 20 then 'Under 20'
		when age between 20 and 29 then '20-29'
		when age between 30 and 39 then '30-39'
		when age between 40 and 49 then '40-49'
		when age is null then 'unknown'
		else '50 and above'
end as age_group,
case 
		when life_span >= 12 and total_sales > 5000 then 'VIP'
		when life_span >= 12 and total_sales <= 5000 then 'Regular'
		else 'New'
end as customer_segment,
last_order_date,
timestampdiff(month, last_order_date, now()) as recency,
total_order,
total_sales,
total_quantity_purchased,
total_products,
life_span,
case when total_sales = 0 then 0
		else round((total_sales / total_order), 0)
end as avg_order_value,
	case when life_span = 0 then total_sales
		else round((total_sales / life_span), 0)
end as avg_monthly_spend
from customer_aggregation
;
